-- Warteliste und Partner-Anfragen fuer mitspieler.app
create table if not exists public.warteliste (
  id bigint generated always as identity primary key,
  email text not null unique check (length(email) <= 200 and email ~* '^[^@\s]+@[^@\s]+\.[a-z]{2,}$'),
  stadt text not null check (length(stadt) between 2 and 60),
  modus text not null default 'freunde' check (modus in ('freunde','dating','beides')),
  quelle text check (length(quelle) <= 40),
  eingeladen_von text check (length(eingeladen_von) <= 12),
  code text not null unique default upper(substr(md5(random()::text || clock_timestamp()::text), 1, 7)),
  erstellt timestamptz not null default now()
);
alter table public.warteliste enable row level security;

create table if not exists public.partner_anfragen (
  id bigint generated always as identity primary key,
  name text not null check (length(name) between 2 and 120),
  kontakt text not null check (length(kontakt) between 3 and 200),
  nachricht text check (length(nachricht) <= 1000),
  erstellt timestamptz not null default now()
);
alter table public.partner_anfragen enable row level security;

-- Keine direkten Lese- oder Schreibrechte fuer Besucher, nur ueber die Funktionen unten
revoke all on public.warteliste from anon, authenticated;
revoke all on public.partner_anfragen from anon, authenticated;

create or replace function public.warteliste_eintragen(p_email text, p_stadt text, p_modus text, p_quelle text default null, p_von text default null)
returns json language plpgsql security definer set search_path = public as $$
declare r public.warteliste;
begin
  insert into public.warteliste(email, stadt, modus, quelle, eingeladen_von)
  values (lower(trim(p_email)), trim(p_stadt), coalesce(nullif(p_modus,''),'freunde'), nullif(left(p_quelle,40),''), nullif(upper(left(p_von,12)),''))
  on conflict (email) do update set stadt = excluded.stadt, modus = excluded.modus
  returning * into r;
  return json_build_object('code', r.code, 'stadt', r.stadt,
    'anzahl', (select count(*) from public.warteliste w where lower(w.stadt) = lower(r.stadt)));
end $$;

create or replace function public.warteliste_anzahl(p_stadt text default 'Würzburg')
returns integer language sql security definer set search_path = public as $$
  select count(*)::int from public.warteliste where lower(stadt) = lower(p_stadt);
$$;

create or replace function public.partner_anfrage(p_name text, p_kontakt text, p_nachricht text default null)
returns boolean language plpgsql security definer set search_path = public as $$
begin
  insert into public.partner_anfragen(name, kontakt, nachricht) values (trim(p_name), trim(p_kontakt), nullif(trim(p_nachricht),''));
  return true;
end $$;

revoke all on function public.warteliste_eintragen(text,text,text,text,text) from public;
revoke all on function public.warteliste_anzahl(text) from public;
revoke all on function public.partner_anfrage(text,text,text) from public;
grant execute on function public.warteliste_eintragen(text,text,text,text,text) to anon;
grant execute on function public.warteliste_anzahl(text) to anon;
grant execute on function public.partner_anfrage(text,text,text) to anon;

-- Uebersicht fuer dich: Anmeldungen pro Stadt
create or replace view public.anmeldungen_pro_stadt with (security_invoker = true) as
  select stadt, count(*) as anmeldungen, max(erstellt) as letzte from public.warteliste group by stadt order by 2 desc;
revoke all on public.anmeldungen_pro_stadt from anon, authenticated;
