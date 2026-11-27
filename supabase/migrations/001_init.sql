-- =====================================================
-- KosFinder - Initial Database Migration
-- File: supabase/migrations/001_init.sql
-- =====================================================

-- 1. TABEL PROFILES
create table public.profiles (
    id uuid primary key references auth.users(id) on delete cascade,
    role text not null default 'owner'
        check (role in ('owner', 'admin')),
    created_at timestamptz not null default now()
);

-- 2. TABEL KOS
create table public.kos (
    id uuid primary key default gen_random_uuid(),
    owner_id uuid not null references public.profiles(id) on delete cascade,
    name text not null,
    price numeric(12,2) not null check (price >= 0),
    facilities text not null,
    photo_path text not null,
    address text,
    latitude double precision check (latitude between -90 and 90),
    longitude double precision check (longitude between -180 and 180),
    status text not null default 'pending'
        check (status in ('pending', 'approved', 'rejected')),
    rejection_reason text,
    reviewed_by uuid references public.profiles(id),
    reviewed_at timestamptz,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint rejected_requires_reason
        check (
            status <> 'rejected'
            or nullif(trim(rejection_reason), '') is not null
        )
);

-- 3. MEMBUAT PROFILE OTOMATIS SAAT USER MENDAFTAR
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (id, role)
    values (new.id, 'owner');

    return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

-- 4. FUNGSI PEMERIKSA ADMIN
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1
        from public.profiles
        where id = (select auth.uid())
          and role = 'admin'
    );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- 5. MELINDUNGI KOLOM DAN STATUS SAAT UPDATE KOS
create or replace function public.prepare_kos_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    -- Kepemilikan kos tidak boleh dipindahkan melalui UPDATE.
    new.owner_id := old.owner_id;
    new.updated_at := now();

    if public.is_admin() then

        -- Admin wajib memberikan alasan ketika menolak.
        if new.status = 'rejected' then
            if nullif(trim(new.rejection_reason), '') is null then
                raise exception 'Alasan penolakan wajib diisi.';
            end if;

            new.reviewed_by := auth.uid();
            new.reviewed_at := now();

        elsif new.status = 'approved' then
            new.rejection_reason := null;
            new.reviewed_by := auth.uid();
            new.reviewed_at := now();

        else
            new.rejection_reason := null;
            new.reviewed_by := null;
            new.reviewed_at := null;
        end if;

    elsif old.owner_id = auth.uid() then

        -- Pemilik hanya mengedit data dan mengirim ulang pengajuan.
        -- Informasi pemeriksaan admin selalu direset.
        new.status := 'pending';
        new.rejection_reason := null;
        new.reviewed_by := null;
        new.reviewed_at := null;

    else
        raise exception 'Tidak memiliki izin untuk mengubah data kos.';
    end if;

    return new;
end;
$$;

create trigger before_kos_update
before update on public.kos
for each row execute procedure public.prepare_kos_update();

-- 6. MENGAKTIFKAN ROW LEVEL SECURITY
alter table public.profiles enable row level security;
alter table public.kos enable row level security;

-- 7. HAK AKSES TABEL
grant select on public.profiles to authenticated;
grant select on public.kos to anon, authenticated;
grant insert, update, delete on public.kos to authenticated;

-- 8. POLICY PROFILES
create policy "profiles_select_own_or_admin"
on public.profiles
for select
to authenticated
using (
    id = (select auth.uid())
    or (select public.is_admin())
);

-- 9. POLICY SELECT KOS
create policy "kos_select_public_owner_admin"
on public.kos
for select
to anon, authenticated
using (
    status = 'approved'
    or owner_id = (select auth.uid())
    or (select public.is_admin())
);

-- 10. POLICY INSERT KOS
create policy "kos_insert_owner"
on public.kos
for insert
to authenticated
with check (
    owner_id = (select auth.uid())
    and status = 'pending'
);

-- 11. POLICY UPDATE OLEH PEMILIK
create policy "kos_update_owner"
on public.kos
for update
to authenticated
using (
    owner_id = (select auth.uid())
)
with check (
    owner_id = (select auth.uid())
    and status = 'pending'
);

-- 12. POLICY UPDATE OLEH ADMIN
create policy "kos_update_admin"
on public.kos
for update
to authenticated
using (
    (select public.is_admin())
)
with check (
    (select public.is_admin())
);

-- 13. POLICY DELETE OLEH PEMILIK
create policy "kos_delete_owner"
on public.kos
for delete
to authenticated
using (
    owner_id = (select auth.uid())
);

-- 14. STORAGE BUCKET FOTO KOS
insert into storage.buckets (id, name, public)
values ('kos-photos', 'kos-photos', true);

-- Foto dapat dilihat secara publik.
create policy "kos_photos_public_read"
on storage.objects
for select
to public
using (
    bucket_id = 'kos-photos'
);

-- Pemilik hanya dapat mengunggah foto ke folder miliknya.
create policy "kos_photos_owner_insert"
on storage.objects
for insert
to authenticated
with check (
    bucket_id = 'kos-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- Pemilik hanya dapat mengubah foto di folder miliknya.
create policy "kos_photos_owner_update"
on storage.objects
for update
to authenticated
using (
    bucket_id = 'kos-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
)
with check (
    bucket_id = 'kos-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- Pemilik hanya dapat menghapus foto di folder miliknya.
create policy "kos_photos_owner_delete"
on storage.objects
for delete
to authenticated
using (
    bucket_id = 'kos-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

-- =====================================================
-- END OF MIGRATION
-- =====================================================
