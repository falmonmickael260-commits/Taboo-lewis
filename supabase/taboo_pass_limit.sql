-- Apply after original_taboo_restore.sql. The room update serializes concurrent actions.
alter table public.taboo_rooms add column if not exists passes_used smallint
  not null default 0 check (passes_used between 0 and 2);

create or replace function public.taboo_count_passes()
returns trigger language plpgsql set search_path='' as $$
begin
  if new.turn_number is distinct from old.turn_number or new.status = 'lobby' then
    new.passes_used := 0;
  elsif new.status = 'playing' and new.last_action = 'pass' then
    if old.passes_used >= 2 then
      raise exception 'Tu as déjà passé deux cartes pendant ce tour.';
    end if;
    new.passes_used := old.passes_used + 1;
  end if;
  return new;
end $$;

create or replace trigger taboo_pass_limit
before update of last_action, turn_number on public.taboo_rooms
for each row execute function public.taboo_count_passes();
