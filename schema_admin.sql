-- YBST v4: yönetici (öğretim elemanı) paneli
create extension if not exists pgcrypto with schema extensions;
drop function if exists ybst_admin_login(text, text);
drop function if exists ybst_admin_roster(text, text, int);
drop function if exists ybst_admin_save(text, text, int, json);
drop function if exists ybst_admin_id(text, text);
drop table if exists admins cascade;

create table admins (
  id serial primary key, username text unique not null, pw_hash text not null,
  full_name text not null, instructor_id int references instructors(id)
);
alter table admins enable row level security;

-- Yönetici: "Öğretim Elemanı A" (instructor 1). Şifre veritabanında bcrypt ile saklanır.
insert into admins (username, pw_hash, full_name, instructor_id)
values ('ADMIN_KULLANICI_ADI', extensions.crypt('DEGISTIR_BENI', extensions.gen_salt('bf')), 'Öğretim Elemanı A', 1);

-- Bu öğretim elemanına iki güncel ders atanır: Fizik II (tüm bölümler) ve Algoritma ve Programlama
update courses set instructor_id = 1 where id = 6;

create function ybst_admin_id(p_user text, p_pw text) returns int
language sql security definer set search_path = public, extensions as $$
  select instructor_id from admins where username = p_user and pw_hash = crypt(p_pw, pw_hash) $$;

create function ybst_admin_login(p_user text, p_pw text) returns json
language plpgsql security definer set search_path = public, extensions as $$
declare a admins;
begin
  select * into a from admins where username = p_user and pw_hash = crypt(p_pw, pw_hash);
  if not found then return null; end if;
  return json_build_object('name', a.full_name,
    'title', (select title from instructors where id = a.instructor_id),
    'courses', (select coalesce(json_agg(json_build_object('id', c.id, 'code', c.code, 'name', c.name, 'term', c.term, 'credit', c.credit, 'akts', c.akts,
        'students', (select count(*) from grades g where g.course_id = c.id),
        'finals', (select count(*) from grades g where g.course_id = c.id and g.final is not null)) order by c.term desc, c.code), '[]'::json)
      from courses c where c.instructor_id = a.instructor_id and c.id in (select course_id from grades)));
end $$;

create function ybst_admin_roster(p_user text, p_pw text, p_course int) returns json
language plpgsql security definer set search_path = public, extensions as $$
declare iid int;
begin
  iid := ybst_admin_id(p_user, p_pw);
  if iid is null or not exists (select 1 from courses where id = p_course and instructor_id = iid) then return null; end if;
  return (select coalesce(json_agg(json_build_object('student_id', s.id, 'student_no', s.student_no, 'name', s.full_name, 'department', d.name,
            'midterm', g.midterm, 'final', g.final, 'absent_hours', g.absent_hours) order by s.id), '[]'::json)
          from grades g join students s on s.id = g.student_id join departments d on d.id = s.department_id where g.course_id = p_course);
end $$;

create function ybst_admin_save(p_user text, p_pw text, p_course int, p_rows json) returns json
language plpgsql security definer set search_path = public, extensions as $$
declare iid int; r json; n int := 0; cname text; oldf int; nf int; nm int; na int; sid int; sender text;
begin
  iid := ybst_admin_id(p_user, p_pw);
  if iid is null or not exists (select 1 from courses where id = p_course and instructor_id = iid) then return null; end if;
  select name into cname from courses where id = p_course;
  select title || ' ' || name into sender from instructors where id = iid;
  for r in select * from json_array_elements(p_rows) loop
    sid := (r->>'student_id')::int; nm := (r->>'midterm')::int; nf := nullif(r->>'final', '')::int; na := (r->>'absent_hours')::int;
    if nm is null or nm < 0 or nm > 100 or nf < 0 or nf > 100 or na is null or na < 0 then raise exception 'Geçersiz değer'; end if;
    select final into oldf from grades where student_id = sid and course_id = p_course;
    update grades set midterm = nm, final = nf, absent_hours = na where student_id = sid and course_id = p_course;
    if nf is not null and nf is distinct from oldf then
      insert into messages (student_id, sender, subject, body, sent)
      values (sid, sender, cname || ' final notunuz açıklandı', 'Final notunuz sisteme girilmiştir. Not Listesi sayfasından görüntüleyebilirsiniz.', current_date);
    end if;
    n := n + 1;
  end loop;
  return json_build_object('updated', n);
end $$;

grant execute on function ybst_admin_login(text, text) to anon;
grant execute on function ybst_admin_roster(text, text, int) to anon;
grant execute on function ybst_admin_save(text, text, int, json) to anon;
