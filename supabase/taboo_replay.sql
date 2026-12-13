-- Apply after original_taboo_restore.sql. Keep history local to each room.
alter table public.taboo_rooms
 add column if not exists previous_card_ids integer[] not null default '{}',
 add column if not exists cycle_card_ids integer[] not null default '{}';

create or replace function public.taboo_ui_next_card(p_room_id uuid)
returns integer language plpgsql security definer set search_path=''
as $$
declare r public.taboo_rooms%rowtype; picked integer; recycled boolean;
begin
 select * into strict r from public.taboo_rooms where id=p_room_id for update;
 -- Always exclude both games. Prefer cards never drawn in this cycle.
 select id,id=any(r.cycle_card_ids) into picked,recycled
 from public.taboo_cards
 where not(id=any(r.used_card_ids)) and not(id=any(r.previous_card_ids))
 order by id=any(r.cycle_card_ids), random() limit 1;

 -- Leave at least one playable card for the next game even after extreme passing.
 if picked is null or cardinality(r.used_card_ids)>=(select count(*)-1 from public.taboo_cards) then
  update public.taboo_rooms set status='finished',turn_ends_at=null,current_card_id=null
   where id=p_room_id;
  return null;
 end if;
 if recycled then r.cycle_card_ids:='{}'; end if;
 update public.taboo_rooms set current_card_id=picked,
  cycle_card_ids=array_append(r.cycle_card_ids,picked),
  used_card_ids=array_append(r.used_card_ids,picked)
 where id=p_room_id;
 return picked;
end $$;
create or replace function public.taboo_ui_restart_game(p_code text,p_token text)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v_room public.taboo_rooms%rowtype;v_uid uuid;
begin
 select * into v_room from public.taboo_rooms where code=upper(trim(p_code)) for update;
 if v_room.id is null then raise exception 'Room introuvable.'; end if;
 v_uid:=public.taboo_ui_member(v_room.id,p_token);
 if v_uid is null or v_uid is distinct from v_room.host_player_id then raise exception 'Seul l hote peut relancer.'; end if;
 if v_room.status='playing' then raise exception 'La partie est en cours.'; end if;
 update public.taboo_rooms set status='lobby',score_a=0,score_b=0,turn_number=0,
  turn_ends_at=null,current_team='A',current_card_id=null,
  previous_card_ids=case when status='finished' then used_card_ids else previous_card_ids end,
  used_card_ids='{}',
  guesser_id=null,referee_id=null,last_action=null,last_action_at=null where id=v_room.id;
 update public.taboo_players set role='player' where room_id=v_room.id;
 return public.taboo_ui_state(v_room.code,p_token);
end $$;
