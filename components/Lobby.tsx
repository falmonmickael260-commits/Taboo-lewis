"use client";

import PlayerList from "@/components/PlayerList";
import { teamPlayers } from "@/lib/game";
import { DEFAULT_TURNS, MAX_TURNS, MAX_PER_TEAM, type Player, type Room, type Team } from "@/lib/types";

interface Props {
  room: Room;
  players: Player[];
  myId: string | null;
  onlineIds: Set<string>;
  busy: boolean;
  onTurns: (turns: number) => void;
  onPack: (pack: number) => void;
  onStart: () => void;
  onSwitchTeam: (team: Team) => void;
  onRules: () => void;
  onInvite?: () => void;
}

export default function Lobby({
  room,
  players,
  myId,
  onlineIds,
  busy,
  onTurns,
  onPack,
  onStart,
  onSwitchTeam,
  onRules,
  onInvite,
}: Props) {
  const turns = room.turn_limit ?? DEFAULT_TURNS;
  const teamA = teamPlayers(players, "A");
  const teamB = teamPlayers(players, "B");
  const isHost = room.host_player_id === myId;
  const me = players.find((p) => p.id === myId) ?? null;
  const canStart = teamA.length > 0 && teamB.length > 0;
  const otherTeam: Team = me?.team === "A" ? "B" : "A";
  const otherFull =
    (otherTeam === "A" ? teamA.length : teamB.length) >= MAX_PER_TEAM;

  return (
    <div className="space-y-5">
      <div className="panel p-5 text-center animate-pop">
        <p className="text-[10px] font-black uppercase tracking-[0.2em] text-slate-500">
          Code de la partie
        </p>
        <p className="mt-1.5 text-5xl font-black tracking-[0.3em] text-white sm:text-6xl">
          {room.code}
        </p>
        <p className="mt-3 text-sm font-medium text-slate-400">
          Partage ce code — ou le lien — pour remplir les équipes.
        </p>

        {onInvite && <button type="button" onClick={onInvite} className="btn-ghost mt-4 w-full py-3.5 text-[11px]">Inviter mes amis Revanche Games</button>}
        <button
          type="button"
          onClick={onRules}
          className="btn-ghost mt-4 w-full py-3.5 text-[11px]"
        >
          ❓ Comment jouer ?
        </button>
      </div>

      <section className="panel flex items-center justify-between gap-3 p-4">
        <div>
          <h2 className="font-black text-white">Nombre de manches</h2>
          <p className="text-sm text-slate-300">{turns / 2} par équipe</p>
        </div>
        {isHost && room.turn_limit != null ? (
          <select aria-label="Nombre de manches" value={turns} disabled={busy}
            onChange={(event) => onTurns(Number(event.target.value))}
            className="min-h-12 rounded-xl border border-white/20 bg-ink-800 px-4 font-black text-white">
            {Array.from({ length: MAX_TURNS / 2 }, (_, i) => (i + 1) * 2).map(n => (
              <option key={n} value={n}>{n}</option>
            ))}
          </select>
        ) : <strong className="text-white">{turns}</strong>}
      </section>

      <section className="panel p-4" aria-label="Choix du pack">
        <div className="flex items-center justify-between gap-2">
          <h2 className="font-black text-white">{isHost ? "Choisis ton pack" : "Pack de la partie"}</h2>
          <span className="text-sm font-bold text-emerald-300" aria-live="polite">
            Pack {room.pack_id ?? 1} · 300 mots
          </span>
        </div>
        {isHost && (
          <div className="mt-3 grid grid-cols-5 gap-2">
            {Array.from({ length: 10 }, (_, i) => i + 1).map(pack => {
              const selected = (room.pack_id ?? 1) === pack;
              return (
                <button key={pack} type="button" aria-label={`Pack ${pack}`}
                  aria-pressed={selected} disabled={busy}
                  onClick={() => !selected && onPack(pack)}
                  className={`min-h-12 rounded-xl border text-lg font-black transition focus-visible:outline focus-visible:outline-2 focus-visible:outline-white ${selected
                    ? "border-emerald-300 bg-emerald-300 text-slate-950"
                    : "border-white/15 bg-white/5 text-white hover:bg-white/10"}`}>
                  {pack}
                </button>
              );
            })}
          </div>
        )}
        <p className="mt-3 text-xs leading-5 text-slate-300">
          Disney et vie quotidienne dans chaque pack. Aucun mot en commun entre les packs.
          {isHost && " Après une partie, le pack suivant est proposé."}
        </p>
      </section>

      <div className="grid gap-3.5 sm:grid-cols-2">
        <PlayerList
          team="A"
          players={teamA}
          hostId={room.host_player_id}
          myId={myId}
          onlineIds={onlineIds}
        />
        <PlayerList
          team="B"
          players={teamB}
          hostId={room.host_player_id}
          myId={myId}
          onlineIds={onlineIds}
        />
      </div>

      {me && (
        <button
          type="button"
          onClick={() => onSwitchTeam(otherTeam)}
          disabled={busy || otherFull}
          className="btn-ghost w-full py-3.5 text-[11px]"
        >
          {otherFull
            ? `Équipe ${otherTeam} complète`
            : `Passer dans l’équipe ${otherTeam}`}
        </button>
      )}

      {isHost ? (
        <div className="animate-slide-up">
          <button
            type="button"
            onClick={onStart}
            disabled={!canStart || busy}
            className="btn-primary w-full py-5 text-base"
          >
            {busy ? "Lancement…" : "Commencer la partie"}
          </button>
          {!canStart && (
            <p className="mt-2.5 text-center text-xs font-semibold text-slate-500">
              Il faut au moins un joueur dans chaque équipe.
            </p>
          )}
        </div>
      ) : (
        <div className="rounded-2xl border border-white/10 bg-white/[0.03] px-4 py-5 text-center animate-slide-up">
          <p className="text-sm font-black uppercase tracking-wider text-white">
            En attente de l’hôte
          </p>
          <p className="mt-1 text-xs font-medium text-slate-400">
            Seul l’hôte peut lancer la partie.
          </p>
        </div>
      )}
    </div>
  );
}
