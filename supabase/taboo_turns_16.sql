-- Apply last, after taboo_replay.sql and taboo_pass_limit.sql.
begin;
alter table public.taboo_rooms add column if not exists turn_limit integer
 not null default 12 check (turn_limit between 2 and 32 and turn_limit % 2 = 0);

create or replace function public.taboo_ui_select_turns(p_code text,p_token text,p_turns integer)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare r public.taboo_rooms%rowtype;
begin
 select * into r from public.taboo_rooms where code=upper(trim(p_code)) for update;
 if r.id is null or r.host_player_id is null or public.taboo_ui_member(r.id,p_token) is distinct from r.host_player_id
 then raise exception 'Seul l’hôte peut choisir les manches.'; end if;
 if r.status <> 'lobby' then raise exception 'Partie déjà lancée.'; end if;
 if p_turns is null or p_turns not between 2 and 32 or p_turns % 2 <> 0 then raise exception 'Choisis un nombre pair entre 2 et 32.'; end if;
 update public.taboo_rooms set turn_limit=p_turns where id=r.id;
 return public.taboo_ui_state(r.code,p_token);
end $$;
revoke all on function public.taboo_ui_select_turns(text,text,integer) from public;
grant execute on function public.taboo_ui_select_turns(text,text,integer) to anon,authenticated;

create or replace function public.taboo_ui_join_room(p_code text,p_name text,p_team text,p_token text)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_room public.taboo_rooms%rowtype;v_uid uuid;v_name text:=left(trim(coalesce(p_name,'')),20);
v_team text:=upper(trim(coalesce(p_team,'')));v_n integer;
begin
 if v_name='' then raise exception 'Choisis un pseudo.'; end if;
 if v_team not in ('A','B') then raise exception 'Equipe invalide.'; end if;
 if p_token is null or p_token !~ '^[a-f0-9]{64}$' then raise exception 'Session joueur invalide.'; end if;
 select * into v_room from public.taboo_rooms where code=upper(trim(p_code)) for update;
 if v_room.id is null then raise exception 'Room introuvable.'; end if;
 v_uid:=public.taboo_ui_member(v_room.id,p_token);
 if v_room.status<>'lobby' then
  if v_uid is null then raise exception 'La partie a deja commence.'; end if;
  update public.taboo_players set connected=true where id=v_uid;
  return public.taboo_ui_state(v_room.code,p_token);
 end if;
 select count(*) into v_n from public.taboo_players
  where room_id=v_room.id and team=v_team and (v_uid is null or id<>v_uid);
 if v_n>=8 then raise exception 'Cette equipe est complete.'; end if;
 if v_uid is null then
  insert into public.taboo_players(room_id,token_hash,name,team,joined_at)
   values(v_room.id,encode(sha256(decode(p_token,'hex')),'hex'),v_name,v_team,now());
 else
  update public.taboo_players set name=v_name,team=v_team,connected=true where id=v_uid;
 end if;
 return public.taboo_ui_state(v_room.code,p_token);
end $$;

create or replace function public.taboo_ui_end_turn(p_code text,p_token text)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_room public.taboo_rooms%rowtype;v_uid uuid;v_next integer;
begin
 select * into v_room from public.taboo_rooms where code=upper(trim(p_code)) for update;
 if v_room.id is null then raise exception 'Room introuvable.'; end if;
 if v_room.status<>'playing' then return public.taboo_ui_state(v_room.code,p_token); end if;
 v_uid:=public.taboo_ui_member(v_room.id,p_token);
 if v_uid is null then raise exception 'Tu n es pas dans la room.'; end if;
 if now()<v_room.turn_ends_at-interval '1 second' then return public.taboo_ui_state(v_room.code,p_token); end if;
 if v_room.turn_number>=v_room.turn_limit then
  update public.taboo_rooms set status='finished',turn_ends_at=null where id=v_room.id;
  return public.taboo_ui_state(v_room.code,p_token);
 end if;
 v_next:=v_room.turn_number+1;
 update public.taboo_rooms set turn_number=v_next,last_action=null,last_action_at=null,
  turn_ends_at=now()+interval '90 seconds' where id=v_room.id;
 perform public.taboo_ui_assign_roles(v_room.id,v_next);
 perform public.taboo_ui_next_card(v_room.id);
 return public.taboo_ui_state(v_room.code,p_token);
end $$;

create or replace function public.taboo_platform_admit(
 p_code text,p_instance uuid,p_inviter_id uuid,p_inviter_token text,
 p_user_id uuid,p_name text,p_token text
) returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_room public.taboo_rooms%rowtype;v_team text;v_a int;v_b int;v_new uuid;
begin
 if p_inviter_token is null or p_inviter_token !~ '^[a-f0-9]{64}$'
  or p_token is null or p_token !~ '^[a-f0-9]{64}$' then raise exception 'Session invalide.'; end if;
 if p_user_id is null or p_user_id=p_inviter_id
  or not exists(select 1 from public.profiles where id=p_user_id)
  or not exists(select 1 from public.profiles where id=p_inviter_id)
  then raise exception 'Profil invalide.'; end if;
 select * into v_room from public.taboo_rooms where code=upper(trim(p_code)) and id=p_instance for update;
 if v_room.id is null or v_room.status<>'lobby' then raise exception 'Salon ferme.'; end if;
 if not exists(select 1 from public.taboo_players where room_id=v_room.id
  and platform_user_id=p_inviter_id
  and token_hash=encode(sha256(decode(p_inviter_token,'hex')),'hex'))
 then raise exception 'Joueur invitant non verifie.'; end if;
 if exists(select 1 from public.taboo_players where room_id=v_room.id and platform_user_id=p_user_id)
 then raise exception 'Compte deja inscrit dans ce salon.'; end if;
 select count(*) filter(where team='A'),count(*) filter(where team='B')
  into v_a,v_b from public.taboo_players where room_id=v_room.id;
 if v_a>=8 and v_b>=8 then raise exception 'Salon complet.'; end if;
 v_team:=case when v_a>=8 then 'B' when v_b>=8 then 'A'
    when v_a<=v_b then 'A' else 'B' end;
 insert into public.taboo_players(room_id,token_hash,name,team,platform_user_id,joined_at)
 values(v_room.id,encode(sha256(decode(p_token,'hex')),'hex'),
  left(trim(coalesce(p_name,'')),20),v_team,p_user_id,now())
 returning id into v_new;
 return jsonb_build_object('code',v_room.code,'token',p_token,'playerId',v_new);
end $$;
revoke all on function public.taboo_platform_admit(text,uuid,uuid,text,uuid,text,text) from public,anon,authenticated;
grant execute on function public.taboo_platform_admit(text,uuid,uuid,text,uuid,text,text) to service_role;

create or replace function public.taboo_platform_bind_member(p_code text,p_token text,p_user_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_room public.taboo_rooms%rowtype;v_player public.taboo_players%rowtype;v_count integer;
begin
 if p_token is null or p_token !~ '^[a-f0-9]{64}$' then raise exception 'Session invalide.'; end if;
 if p_user_id is null or not exists(select 1 from public.profiles where id=p_user_id)
 then raise exception 'Profil introuvable.'; end if;
 select * into v_room from public.taboo_rooms where code=upper(trim(p_code));
 if v_room.id is null then raise exception 'Salon introuvable.'; end if;
 select * into v_player from public.taboo_players where room_id=v_room.id
  and token_hash=encode(sha256(decode(p_token,'hex')),'hex') for update;
 if v_player.id is null then raise exception 'Rejoins le salon avant d inviter un ami.'; end if;
 if v_player.platform_user_id is not null and v_player.platform_user_id<>p_user_id
 then raise exception 'Cette session appartient a un autre compte.'; end if;
 if exists(select 1 from public.taboo_players where room_id=v_room.id
   and platform_user_id=p_user_id and id<>v_player.id)
 then raise exception 'Ce compte participe deja.'; end if;
 update public.taboo_players set platform_user_id=p_user_id where id=v_player.id;
 select count(*) into v_count from public.taboo_players where room_id=v_room.id;
 return jsonb_build_object('code',v_room.code,'instance',v_room.id::text,
   'capacity',16,'count',v_count,'status',case when v_room.status='lobby' then 'open'
   when v_room.status='playing' then 'started' else 'closed' end);
end $$;
revoke all on function public.taboo_platform_bind_member(text,text,uuid) from public,anon,authenticated;
grant execute on function public.taboo_platform_bind_member(text,text,uuid) to service_role;
commit;
