// Exécuter avec node scripts/pack-sql.mjs > packs.sql après taboo_replay.sql.
// Remplacement atomique. Ne touche pas aux scores ni aux joueurs.
import "./validate-cards.mjs";
import { readFileSync } from "node:fs";
const cards = JSON.parse(readFileSync(new URL("../data/cards.json", import.meta.url), "utf8"));
const quote = s => "'" + s.replaceAll("'", "''") + "'";
const rows = cards.map(c => {
  const hints = c.forbidden.map(quote).join(",");
  return `(${c.id},${quote(c.word)},array[${hints}],${quote(c.category)},${c.pack_id})`;
});
console.log(`begin;
set local lock_timeout='2s';
do $$begin
 if exists(select from public.taboo_rooms where turn_ends_at > clock_timestamp()-interval '2 seconds')
 then raise exception 'Manche en cours'; end if;
end$$;
insert into public.taboo_cards(id,word,forbidden,category,pack_id) values
${rows.join(",\n")}
on conflict(id) do update set word=excluded.word, forbidden=excluded.forbidden,
category=excluded.category, pack_id=excluded.pack_id;
commit;`);
