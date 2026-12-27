-- Zählt Fragen an den KI-Tutor je Nutzer und Tag; gespeichert werden keine Inhalte.
create table public.tutor_usage (
  user_id uuid not null,
  tag date not null,
  anzahl integer not null default 0,
  primary key (user_id, tag)
);
alter table public.tutor_usage enable row level security;
revoke all on public.tutor_usage from anon, authenticated;

create function public.tutor_claim() returns text
language plpgsql security definer set search_path = ''
as $$
declare n integer;
begin
  if auth.uid() is null or not public.is_allowed() then
    return 'gesperrt';
  end if;
  insert into public.tutor_usage as u (user_id, tag, anzahl)
  values (auth.uid(), (now() at time zone 'Europe/Berlin')::date, 1)
  on conflict (user_id, tag) do update set anzahl = u.anzahl + 1 where u.anzahl < 80
  returning u.anzahl into n;
  return case when n is null then 'limit' else 'ok' end;
end $$;
revoke all on function public.tutor_claim() from public, anon;
grant execute on function public.tutor_claim() to authenticated;
