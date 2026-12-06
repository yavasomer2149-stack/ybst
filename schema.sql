-- YBST v2: üniversite bilgi sistemi (50 anonim öğrenci, 3 bölüm, 2 dönem, topluluklar)
drop function if exists ybst_login(text, text);
drop function if exists ybst_toggle_club(text, text, int);
drop function if exists ybst_score(int, int);
drop table if exists club_members, club_events, clubs, announcements, exams, schedule, grades, courses, students, instructors, departments cascade;

create table departments (id int primary key, faculty text not null, name text not null);
create table instructors (id int primary key, title text not null, name text not null);
create table students (
  id int primary key, student_no text unique not null, pin text not null, full_name text not null,
  email text not null, department_id int references departments(id), class_year int not null,
  enroll_year int not null, advisor_id int references instructors(id)
);
create table courses (
  id int primary key, code text not null, name text not null, credit int not null, akts int not null,
  type text not null, term text not null, instructor_id int references instructors(id),
  department_id int references departments(id)  -- null = tüm bölümlerin ortak dersi
);
create table grades (
  student_id int references students(id) on delete cascade,
  course_id int references courses(id) on delete cascade,
  midterm int not null, final int, absent_hours int not null default 0,
  primary key (student_id, course_id)
);
create table schedule (course_id int references courses(id), day int not null, start_time text not null, end_time text not null, room text not null);
create table exams (course_id int references courses(id), kind text not null, exam_date date not null, exam_time text not null, room text not null);
create table announcements (id int primary key, title text not null, body text not null, category text not null, posted date not null);
create table clubs (id int primary key, name text not null, category text not null, description text not null, meeting_day text not null, location text not null, president text not null);
create table club_events (id int primary key, club_id int references clubs(id), title text not null, event_date date not null, place text not null);
create table club_members (club_id int references clubs(id) on delete cascade, student_id int references students(id) on delete cascade, primary key (club_id, student_id));

alter table departments enable row level security;
alter table instructors enable row level security;
alter table students enable row level security;
alter table courses enable row level security;
alter table grades enable row level security;
alter table schedule enable row level security;
alter table exams enable row level security;
alter table announcements enable row level security;
alter table clubs enable row level security;
alter table club_events enable row level security;
alter table club_members enable row level security;

insert into departments values
 (1,'Mühendislik Fakültesi','Bilgisayar Mühendisliği'),
 (2,'İktisadi ve İdari Bilimler Fakültesi','İşletme'),
 (3,'Fen-Edebiyat Fakültesi','Psikoloji');

insert into instructors
select i, (array['Prof. Dr.','Doç. Dr.','Dr. Öğr. Üyesi','Öğr. Gör.'])[1 + (i % 4)], 'Öğretim Elemanı ' || chr(64 + i)
from generate_series(1,10) i;

insert into students
select i, '2025' || lpad(i::text,3,'0'), lpad(((i*1379) % 9000 + 1000)::text,4,'0'), 'Öğrenci ' || lpad(i::text,2,'0'),
       'ogrenci' || lpad(i::text,2,'0') || '@ybst.edu.tr', 1 + (i % 3), 2, 2025, 1 + (i % 10)
from generate_series(1,50) i;
update students set student_no='2511203068', pin='12345678' where id=1;

insert into courses values
 (1,'FİZ201','Fizik II',3,5,'Zorunlu','2026-2027 Güz',1,null),
 (2,'KİM201','Kimya II',3,5,'Zorunlu','2026-2027 Güz',2,null),
 (3,'BİY201','Biyoloji II',3,4,'Zorunlu','2026-2027 Güz',3,null),
 (4,'MAT201','Matematik II',4,6,'Zorunlu','2026-2027 Güz',4,null),
 (5,'TDL201','Türk Dili II',2,3,'Zorunlu','2026-2027 Güz',5,null),
 (6,'BLM203','Algoritma ve Programlama',4,6,'Zorunlu','2026-2027 Güz',6,1),
 (7,'İŞL203','Yönetim Bilimi',3,5,'Zorunlu','2026-2027 Güz',7,2),
 (8,'PSİ203','Gelişim Psikolojisi',3,5,'Zorunlu','2026-2027 Güz',8,3),
 (11,'FİZ101','Fizik I',3,5,'Zorunlu','2025-2026 Bahar',1,null),
 (12,'KİM101','Kimya I',3,5,'Zorunlu','2025-2026 Bahar',2,null),
 (13,'BİY101','Biyoloji I',3,4,'Zorunlu','2025-2026 Bahar',3,null),
 (14,'MAT101','Matematik I',4,6,'Zorunlu','2025-2026 Bahar',4,null),
 (15,'TDL101','Türk Dili I',2,3,'Zorunlu','2025-2026 Bahar',5,null),
 (16,'BLM103','Programlamaya Giriş',4,6,'Zorunlu','2025-2026 Bahar',6,1),
 (17,'İŞL103','İşletmeye Giriş',3,5,'Zorunlu','2025-2026 Bahar',7,2),
 (18,'PSİ103','Psikolojiye Giriş',3,5,'Zorunlu','2025-2026 Bahar',8,3);

insert into grades
select s.id, c.id,
       50 + abs(hashtext(s.id || '-' || c.id || 'm2')) % 51,
       case when c.term = '2026-2027 Güz' then null else 52 + abs(hashtext(s.id || '-' || c.id || 'f2')) % 49 end,
       abs(hashtext(s.id || '-' || c.id || 'a2')) % 8
from students s join courses c on c.department_id is null or c.department_id = s.department_id;

insert into schedule values
 (1,1,'09:00','11:45','A-201'),(1,4,'13:00','14:45','A-201'),
 (2,2,'09:00','11:45','B-104'),
 (3,3,'13:00','15:45','B-105'),
 (4,4,'09:00','12:45','A-203'),(4,2,'13:00','14:45','A-203'),
 (5,1,'13:00','14:45','C-301'),
 (6,5,'09:00','12:45','LAB-1'),(7,5,'09:00','11:45','D-102'),(8,5,'09:00','11:45','D-205');

insert into exams values
 (1,'Final','2027-01-11','10:00','A-201'),(2,'Final','2027-01-12','10:00','B-104'),
 (3,'Final','2027-01-13','10:00','B-105'),(4,'Final','2027-01-14','10:00','A-203'),
 (5,'Final','2027-01-15','10:00','C-301'),(6,'Final','2027-01-18','13:00','LAB-1'),
 (7,'Final','2027-01-18','10:00','D-102'),(8,'Final','2027-01-19','10:00','D-205');

insert into announcements values
 (1,'2026-2027 Güz Dönemi Final Sınav Programı Yayınlandı','Final sınavları 11-19 Ocak 2027 tarihleri arasında yapılacaktır. Sınav yerlerini Sınav Takvimi sayfasından görebilirsiniz.','Sınav','2026-12-04'),
 (2,'Ders Devam Zorunluluğu Hatırlatması','Teorik derslerde devam zorunluluğu %70, uygulamalı derslerde %80 olarak uygulanmaktadır.','Akademik','2026-12-02'),
 (3,'Bahar Dönemi Ders Kayıt Tarihleri','Bahar dönemi ders kayıtları 1-5 Şubat 2027 tarihleri arasında yapılacaktır. Danışman onayı zorunludur.','Kayıt','2026-11-30'),
 (4,'Kütüphane 7/24 Hizmet Verecek','Final haftasında merkez kütüphane 11-19 Ocak tarihleri arasında kesintisiz açık olacaktır.','Genel','2026-11-28'),
 (5,'Öğrenci Toplulukları Tanıtım Günü','Tüm öğrenci toplulukları 10 Aralık Perşembe günü merkez kampüste stant açacaktır.','Topluluk','2026-11-26'),
 (6,'Yemekhane Ücretlerinde Güncelleme','Öğrenci yemek ücretleri 1 Ocak 2027 itibarıyla güncellenecektir.','Genel','2026-11-24'),
 (7,'Erasmus+ Başvuruları Başladı','2027-2028 Erasmus+ öğrenim hareketliliği başvuruları 20 Aralık tarihine kadar açıktır.','Akademik','2026-11-20'),
 (8,'Burs Başvuru Sonuçları','Başarı bursu başvuru sonuçları öğrenci bilgi sisteminden ilan edilmiştir.','Genel','2026-11-15');

insert into clubs values
 (1,'Yazılım ve Teknoloji Topluluğu','Teknoloji','Yazılım geliştirme, hackathon ve teknoloji sohbetleri düzenler.','Salı','Mühendislik Fakültesi Z-05','Öğrenci 12'),
 (2,'Fotoğrafçılık Topluluğu','Sanat','Fotoğraf gezileri, atölyeler ve yıllık sergi.','Çarşamba','Kültür Merkezi 2. Kat','Öğrenci 23'),
 (3,'Tiyatro Topluluğu','Sanat','Her dönem bir oyun sahneler, oyunculuk atölyeleri yapar.','Perşembe','Kültür Merkezi Sahne','Öğrenci 31'),
 (4,'Satranç Topluluğu','Spor','Haftalık turnuvalar ve üniversiteler arası müsabakalar.','Pazartesi','Öğrenci Merkezi 104','Öğrenci 07'),
 (5,'Müzik Topluluğu','Sanat','Koro, gitar ve oda müziği çalışmaları.','Cuma','Müzik Salonu','Öğrenci 18'),
 (6,'Doğa Sporları Topluluğu','Spor','Yürüyüş, kamp ve doğa fotoğrafı etkinlikleri.','Cumartesi','Kampüs Giriş Meydanı','Öğrenci 40'),
 (7,'Bilim ve Astronomi Topluluğu','Bilim','Gökyüzü gözlemleri, deney günleri ve seminerler.','Çarşamba','Fen-Edebiyat Fakültesi Lab-2','Öğrenci 05'),
 (8,'Girişimcilik Topluluğu','Kariyer','Girişimci konuşmaları, iş fikri yarışmaları ve mentorluk.','Perşembe','İİBF Konferans Salonu','Öğrenci 36');

insert into club_events values
 (1,1,'Güz Hackathonu','2026-12-19','Mühendislik Fakültesi Lab'),
 (2,2,'Kampüs Fotoğraf Yürüyüşü','2026-12-12','Merkez Kampüs'),
 (3,3,'Yeni Oyun Gösterimi','2026-12-23','Kültür Merkezi Sahne'),
 (4,4,'Dönem Sonu Satranç Turnuvası','2026-12-16','Öğrenci Merkezi'),
 (5,5,'Kış Konseri','2026-12-26','Müzik Salonu'),
 (6,6,'Hafta Sonu Kampı','2026-12-13','Kaz Dağları'),
 (7,7,'Geminid Meteor Yağmuru Gözlemi','2026-12-14','Gözlem Terası'),
 (8,8,'İş Fikri Yarışması','2027-01-06','İİBF Konferans Salonu');

insert into club_members select (i % 8) + 1, i from generate_series(1,50) i on conflict do nothing;
insert into club_members select ((i * 3) % 8) + 1, i from generate_series(1,50) i on conflict do nothing;

create function ybst_score(m int, f int) returns numeric language sql immutable as $$
  select case when f is null then m::numeric else m * 0.4 + f * 0.6 end $$;

create function ybst_login(p_no text, p_pin text) returns json
language plpgsql security definer set search_path = public as $$
declare s students; r json;
begin
  select * into s from students where student_no = p_no and pin = p_pin;
  if not found then return null; end if;
  select json_build_object(
    'student', json_build_object('id', s.id, 'student_no', s.student_no, 'full_name', s.full_name, 'email', s.email,
        'class_year', s.class_year, 'enroll_year', s.enroll_year,
        'department', d.name, 'faculty', d.faculty, 'advisor', a.title || ' ' || a.name),
    'grades', (select coalesce(json_agg(json_build_object(
        'course_id', c.id, 'code', c.code, 'name', c.name, 'credit', c.credit, 'akts', c.akts, 'type', c.type, 'term', c.term,
        'instructor', i.title || ' ' || i.name, 'midterm', g.midterm, 'final', g.final, 'absent_hours', g.absent_hours,
        'class_avg', (select round(avg(ybst_score(g2.midterm, g2.final)), 1) from grades g2 where g2.course_id = c.id),
        'class_size', (select count(*) from grades g2 where g2.course_id = c.id),
        'rank', (select count(*) + 1 from grades g2 where g2.course_id = c.id
                   and ybst_score(g2.midterm, g2.final) > ybst_score(g.midterm, g.final))
      ) order by c.term desc, c.code), '[]'::json)
      from grades g join courses c on c.id = g.course_id join instructors i on i.id = c.instructor_id
      where g.student_id = s.id),
    'schedule', (select coalesce(json_agg(json_build_object('course_id', sc.course_id, 'code', c.code, 'name', c.name,
        'day', sc.day, 'start', sc.start_time, 'end', sc.end_time, 'room', sc.room) order by sc.day, sc.start_time), '[]'::json)
      from schedule sc join courses c on c.id = sc.course_id join grades g on g.course_id = c.id and g.student_id = s.id),
    'exams', (select coalesce(json_agg(json_build_object('code', c.code, 'name', c.name, 'kind', e.kind,
        'date', e.exam_date, 'time', e.exam_time, 'room', e.room) order by e.exam_date, e.exam_time), '[]'::json)
      from exams e join courses c on c.id = e.course_id join grades g on g.course_id = c.id and g.student_id = s.id),
    'announcements', (select coalesce(json_agg(json_build_object('id', n.id, 'title', n.title, 'body', n.body,
        'category', n.category, 'posted', n.posted) order by n.posted desc), '[]'::json) from announcements n),
    'clubs', (select coalesce(json_agg(json_build_object('id', cl.id, 'name', cl.name, 'category', cl.category,
        'description', cl.description, 'meeting_day', cl.meeting_day, 'location', cl.location, 'president', cl.president,
        'members', (select count(*) from club_members m where m.club_id = cl.id),
        'joined', exists (select 1 from club_members m where m.club_id = cl.id and m.student_id = s.id),
        'events', (select coalesce(json_agg(json_build_object('title', ev.title, 'date', ev.event_date, 'place', ev.place)
                     order by ev.event_date), '[]'::json) from club_events ev where ev.club_id = cl.id)
      ) order by cl.id), '[]'::json) from clubs cl),
    'classmates', (select coalesce(json_agg(json_build_object('course_id', g2.course_id, 'name', st.full_name,
        'department', dd.name) order by g2.course_id, st.id), '[]'::json)
      from grades g2 join students st on st.id = g2.student_id join departments dd on dd.id = st.department_id
      where st.id <> s.id and g2.course_id in
        (select g.course_id from grades g join courses c on c.id = g.course_id
         where g.student_id = s.id and c.term = '2026-2027 Güz'))
  ) into r
  from departments d, instructors a where d.id = s.department_id and a.id = s.advisor_id;
  return r;
end $$;

create function ybst_toggle_club(p_no text, p_pin text, p_club int) returns boolean
language plpgsql security definer set search_path = public as $$
declare sid int;
begin
  select id into sid from students where student_no = p_no and pin = p_pin;
  if sid is null then return null; end if;
  if exists (select 1 from club_members where club_id = p_club and student_id = sid) then
    delete from club_members where club_id = p_club and student_id = sid; return false;
  else
    insert into club_members values (p_club, sid); return true;
  end if;
end $$;

grant execute on function ybst_login(text, text) to anon;
grant execute on function ybst_toggle_club(text, text, int) to anon;
