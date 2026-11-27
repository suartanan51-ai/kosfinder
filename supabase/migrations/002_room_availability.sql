-- Menambahkan informasi jumlah kamar yang tersedia.
alter table public.kos
add column if not exists available_rooms integer not null default 0
check (available_rooms >= 0);
