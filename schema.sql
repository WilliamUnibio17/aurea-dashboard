-- Ejecutar una sola vez en un proyecto Supabase nuevo.
create table public.profiles(id uuid primary key references auth.users(id), name text not null, role text not null default 'employee' check(role in ('superadmin','admin','employee')));
create table public.garments(id uuid primary key default gen_random_uuid(), sku text unique not null, name text not null, category text not null, size text not null, color text not null, cost numeric not null check(cost>=0), price numeric not null check(price>=0), status text not null default 'available' check(status in ('available','sold')));
create table public.sales_events(id bigint generated always as identity primary key, garment_id uuid references public.garments, actor uuid references public.profiles, status text not null, price numeric not null, created_at timestamptz default now());
create table public.store_settings(id int primary key check(id=1), latitude double precision not null, longitude double precision not null, radius_m numeric not null check(radius_m>0), planned_hours numeric not null check(planned_hours>0));
create table public.attendance(id uuid primary key default gen_random_uuid(), employee_id uuid not null references public.profiles, check_in timestamptz not null default now(), check_out timestamptz, planned_hours numeric not null, check(check_out is null or check_out>=check_in));
create unique index one_open_shift on public.attendance(employee_id) where check_out is null;
create function public.my_role() returns text language sql stable security definer set search_path='' as $$select role from public.profiles where id=auth.uid()$$;
alter table public.profiles enable row level security; alter table public.garments enable row level security; alter table public.attendance enable row level security; alter table public.sales_events enable row level security; alter table public.store_settings enable row level security;
create policy profiles_read on public.profiles for select to authenticated using(id=auth.uid() or public.my_role() in ('admin','superadmin'));
create policy garments_read on public.garments for select to authenticated using(public.my_role() is not null);
create policy garments_insert on public.garments for insert to authenticated with check(public.my_role() in ('admin','superadmin') and status='available');
create policy attendance_read on public.attendance for select to authenticated using(employee_id=auth.uid() or public.my_role() in ('admin','superadmin'));
create policy sales_read on public.sales_events for select to authenticated using(public.my_role() in ('admin','superadmin'));
create function public.change_garment_status(garment_id uuid,new_status text) returns void language plpgsql security definer set search_path='' as $$declare old_status text; sale_price numeric; begin
if public.my_role() is null or new_status is null or new_status not in ('available','sold') then raise exception 'Acceso denegado'; end if;
if new_status='available' and public.my_role() not in ('admin','superadmin') then raise exception 'Solo administradores'; end if;
select status,price into old_status,sale_price from public.garments where id=garment_id for update;
if not found or old_status=new_status then raise exception 'Estado no válido'; end if;
update public.garments set status=new_status where id=garment_id;
insert into public.sales_events(garment_id,actor,status,price) values(garment_id,auth.uid(),new_status,sale_price); end$$;
create function public.mark_attendance(action text,lat double precision,lng double precision,accuracy_m double precision) returns void language plpgsql security definer set search_path='' as $$declare s public.store_settings%rowtype; distance_m double precision; begin
if public.my_role() is null then raise exception 'Acceso denegado'; end if;
select * into s from public.store_settings where id=1; if not found then raise exception 'Configurar ubicación del local primero'; end if;
if lat is null or lng is null or accuracy_m is null or lat not between -90 and 90 or lng not between -180 and 180 or accuracy_m<0 or accuracy_m>100 then raise exception 'Ubicación imprecisa'; end if;
distance_m:=6371000*2*asin(sqrt(least(1.0,power(sin(radians(lat-s.latitude)/2),2)+cos(radians(lat))*cos(radians(s.latitude))*power(sin(radians(lng-s.longitude)/2),2))));
if distance_m>s.radius_m then raise exception 'Fuera del perímetro del local'; end if;
if action='in' then insert into public.attendance(employee_id,planned_hours) values(auth.uid(),s.planned_hours);
elsif action='out' then update public.attendance set check_out=now() where employee_id=auth.uid() and check_out is null; if not found then raise exception 'No hay entrada abierta'; end if;
else raise exception 'Acción inválida'; end if; end$$;
revoke all on function public.change_garment_status(uuid,text),public.mark_attendance(text,double precision,double precision,double precision),public.my_role() from public,anon;
grant execute on function public.change_garment_status(uuid,text),public.mark_attendance(text,double precision,double precision,double precision),public.my_role() to authenticated;
grant select on public.profiles,public.garments,public.attendance,public.sales_events to authenticated; grant insert on public.garments to authenticated;
-- Configurar coordenadas REALES antes de usar asistencia (ejemplo de sintaxis, no ejecutar sin modificar):
-- insert into public.store_settings values (1, LATITUD, LONGITUD, 100, 8);
-- Crear usuario desde Authentication > Users y copiar su UUID:
-- insert into public.profiles values ('UUID-USUARIO','Nombre','superadmin');
