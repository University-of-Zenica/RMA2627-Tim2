-- Planinar.BA: dijeljeni podaci (Supabase). Pokrenuti jednom u SQL Editoru.
create table objave (
  id bigint generated always as identity primary key,
  naziv text not null check (char_length(naziv) between 1 and 120),
  datum text not null check (char_length(datum) <= 20)
);
create table ucesnici (
  id bigint generated always as identity primary key,
  objava_id bigint not null references objave(id) on delete cascade,
  ime text not null check (char_length(ime) between 1 and 80)
);
create table recenzije (
  id bigint generated always as identity primary key,
  mjesto text not null check (char_length(mjesto) <= 80),
  tekst text not null check (char_length(tekst) between 1 and 500)
);

-- Demo pravila: svako može čitati i dodavati, niko ne može mijenjati ni brisati.
alter table objave enable row level security;
alter table ucesnici enable row level security;
alter table recenzije enable row level security;

grant select, insert on objave, ucesnici, recenzije to anon;

create policy citanje on objave for select to anon using (true);
create policy dodavanje on objave for insert to anon with check (true);
create policy citanje on ucesnici for select to anon using (true);
create policy dodavanje on ucesnici for insert to anon with check (true);
create policy citanje on recenzije for select to anon using (true);
create policy dodavanje on recenzije for insert to anon with check (true);
