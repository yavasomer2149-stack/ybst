-- YBST v3: yemekhane, kütüphane, yemek kartı, ders kaydı, kariyer, belge talepleri, mesajlar
drop function if exists ybst_extra(text, text);
drop function if exists ybst_action(text, text, text, int, text);
drop table if exists messages, applications, jobs, doc_requests, registrations, wallet_tx, loans, library_resv, library_halls, menu cascade;

alter table courses add column if not exists quota int;
alter table courses add column if not exists enrolled int;
delete from courses where term = '2026-2027 Bahar';
insert into courses (id, code, name, credit, akts, type, term, instructor_id, department_id, quota, enrolled) values
 (21,'İST202','Olasılık ve İstatistik',3,5,'Zorunlu','2026-2027 Bahar',4,null,60,41),
 (22,'ENG202','Akademik İngilizce',3,4,'Zorunlu','2026-2027 Bahar',9,null,60,38),
 (23,'ATA202','Atatürk İlkeleri ve İnkılap Tarihi',2,3,'Zorunlu','2026-2027 Bahar',10,null,80,52),
 (24,'BİL204','Bilgisayar Uygulamaları',3,4,'Seçmeli','2026-2027 Bahar',6,null,40,33),
 (25,'SAN204','Sanat Tarihi',2,3,'Seçmeli','2026-2027 Bahar',8,null,35,35),
 (26,'SPR204','Spor ve Sağlık',2,3,'Seçmeli','2026-2027 Bahar',5,null,50,20),
 (27,'BLM204','Veri Yapıları',4,7,'Zorunlu','2026-2027 Bahar',6,1,40,30),
 (28,'İŞL204','Muhasebe İlkeleri',3,5,'Zorunlu','2026-2027 Bahar',7,2,40,28),
 (29,'PSİ204','Sosyal Psikoloji',3,5,'Zorunlu','2026-2027 Bahar',8,3,40,25);

create table menu (day date, meal text, items text not null, kcal int not null, primary key (day, meal));
insert into menu
select d::date, m.meal,
  (array['Mercimek Çorbası','Ezogelin Çorbası','Domates Çorbası','Tarhana Çorbası','Yayla Çorbası'])[1 + (x.k % 5)] || ' · ' ||
  (array['Izgara Tavuk','Etli Nohut','Kuru Fasulye','Orman Kebabı','Tavuk Sote','Karnıyarık','Köfte'])[1 + (x.k % 7)] || ' · ' ||
  (array['Pirinç Pilavı','Bulgur Pilavı','Fırın Makarna','Patates Püresi'])[1 + (x.k % 4)] || ' · ' ||
  (array['Cacık','Mevsim Salata','Ayran','Yoğurt','Havuç Salatası'])[1 + (x.k % 5)] || ' · ' ||
  (array['Sütlaç','Revani','Mevsim Meyve','Kemalpaşa','Supangle','Irmik Helvası'])[1 + (x.k % 6)],
  650 + abs(hashtext(d::text || m.meal)) % 250
from generate_series(date '2026-12-01', date '2026-12-31', interval '1 day') d
cross join (values ('Öğle'), ('Akşam')) m(meal)
cross join lateral (select extract(day from d)::int + case when m.meal = 'Akşam' then 3 else 0 end as k) x
where extract(isodow from d) < 6;

create table library_halls (id int primary key, name text not null, capacity int not null, floor text not null, hours text not null, peak int not null);
insert into library_halls values
 (1,'Ana Okuma Salonu',320,'Zemin Kat','08:00 – 24:00',85),
 (2,'Sessiz Çalışma Salonu',120,'1. Kat','08:00 – 24:00',92),
 (3,'Grup Çalışma Odaları',24,'1. Kat','08:00 – 22:00',70),
 (4,'Bilgisayar Laboratuvarı',80,'2. Kat','09:00 – 22:00',75),
 (5,'7/24 Çalışma Salonu',150,'Giriş','7/24',60);
create table library_resv (id serial primary key, student_id int references students(id) on delete cascade, hall_id int references library_halls(id), slot_date date not null, slot text not null, seat text not null);
create table loans (id serial primary key, student_id int references students(id) on delete cascade, title text not null, borrowed date not null, due date not null, renewed boolean not null default false);
insert into loans (student_id, title, borrowed, due)
select s.id, (array['Genel Fizik Ders Kitabı','Organik Kimya','Hücre Biyolojisi','Analiz ve Cebir','Türk Dili ve Kompozisyon','Algoritmalar','Yönetim ve Organizasyon','Gelişim Psikolojisi'])[1 + ((s.id + k) % 8)],
       date '2026-11-20' + (s.id % 10), date '2026-12-08' + ((s.id * k) % 20)
from students s, generate_series(1,2) k;

create table wallet_tx (id serial primary key, student_id int references students(id) on delete cascade, tx_date date not null, descr text not null, amount numeric(8,2) not null);
insert into wallet_tx (student_id, tx_date, descr, amount)
select id, date '2026-11-02', 'Kart Yükleme', 300 from students
union all select id, date '2026-11-23', 'Kart Yükleme', 250 from students
union all select s.id, date '2026-11-03' + ((s.id * k) % 32), (array['Merkez Yemekhane','Kafeterya','Fakülte Kantini'])[1 + (k % 3)], -(array[30,30,45,25])[1 + (k % 4)]
from students s, generate_series(1,10) k;

create table registrations (student_id int references students(id) on delete cascade, course_id int references courses(id) on delete cascade, status text not null default 'Danışman onayı bekliyor', primary key (student_id, course_id));
create table doc_requests (id serial primary key, student_id int references students(id) on delete cascade, doc_type text not null, note text, created date not null default current_date, status text not null default 'Hazırlanıyor');
insert into doc_requests (student_id, doc_type, note, created, status) select id, 'Öğrenci Belgesi', 'Burs başvurusu için', date '2026-10-05', 'Teslim edildi' from students;

create table jobs (id int primary key, company text not null, title text not null, kind text not null, city text not null, deadline date not null, description text not null);
insert into jobs values
 (1,'Şirket A Yazılım','Yazılım Geliştirme Stajyeri','Staj','İstanbul','2027-01-15','Web geliştirme ekibinde 2 aylık yaz stajı. Temel programlama bilgisi yeterlidir.'),
 (2,'Şirket B Finans','İş Analisti Stajyeri','Staj','Ankara','2027-01-20','Finans operasyonları ekibinde raporlama ve veri analizi.'),
 (3,'Şirket C Danışmanlık','Yarı Zamanlı Araştırma Asistanı','Yarı Zamanlı','İzmir','2026-12-28','Haftada 15 saat, uzaktan çalışma imkânı.'),
 (4,'Şirket D Sağlık','Psikolojik Danışma Stajyeri','Staj','Bursa','2027-02-01','Klinik gözlem ve vaka destek çalışmaları.'),
 (5,'Şirket E Teknoloji','Veri Bilimi Stajyeri','Staj','İstanbul','2027-01-10','Python ile veri analizi ve model geliştirme.'),
 (6,'Şirket F Perakende','Kampüs Temsilcisi','Yarı Zamanlı','Balıkesir','2026-12-31','Kampanya organizasyonu ve öğrenci etkinlikleri.'),
 (7,'Şirket G Lojistik','Operasyon Stajyeri','Staj','Bandırma','2027-01-25','Depo ve sevkiyat planlama süreçleri.'),
 (8,'Şirket H Eğitim','Mezun Programı – Eğitim Uzmanı','Mezun','İstanbul','2027-03-01','Yeni mezunlar için 12 aylık gelişim programı.');
create table applications (student_id int references students(id) on delete cascade, job_id int references jobs(id), primary key (student_id, job_id));

create table messages (id serial primary key, student_id int references students(id) on delete cascade, sender text not null, subject text not null, body text not null, sent date not null, is_read boolean not null default false);
insert into messages (student_id, sender, subject, body, sent, is_read)
select s.id, 'Danışman: ' || a.title || ' ' || a.name, 'Dönem Sonu Danışman Görüşmesi',
       'Bahar dönemi ders seçimi öncesinde 15-19 Aralık tarihleri arasında görüşme yapmak istiyorum. Uygun olduğunuz saati bana iletebilirsiniz.', date '2026-12-03', false
from students s join instructors a on a.id = s.advisor_id
union all select id, 'Öğrenci İşleri', 'Belge talebiniz tamamlandı', 'Öğrenci belgeniz hazırlanmış ve sisteme yüklenmiştir. Belge Talepleri sayfasından görüntüleyebilirsiniz.', date '2026-10-06', true from students
union all select id, 'Kütüphane', 'İade tarihi yaklaşıyor', 'Ödünç aldığınız kitapların iade tarihlerini kontrol ediniz. Süresi geçen kitaplar için günlük ceza uygulanır.', date '2026-12-05', false from students;

alter table menu enable row level security; alter table library_halls enable row level security; alter table library_resv enable row level security;
alter table loans enable row level security; alter table wallet_tx enable row level security; alter table registrations enable row level security;
alter table doc_requests enable row level security; alter table jobs enable row level security; alter table applications enable row level security;
alter table messages enable row level security;

create function ybst_extra(p_no text, p_pin text) returns json
language plpgsql security definer set search_path = public as $$
declare sid int; did int;
begin
  select id, department_id into sid, did from students where student_no = p_no and pin = p_pin;
  if sid is null then return null; end if;
  return json_build_object(
    'menu', (select coalesce(json_agg(json_build_object('day', day, 'meal', meal, 'items', items, 'kcal', kcal) order by day), '[]'::json) from menu),
    'halls', (select coalesce(json_agg(row_to_json(h) order by h.id), '[]'::json) from library_halls h),
    'resv', (select coalesce(json_agg(json_build_object('id', r.id, 'hall_id', r.hall_id, 'hall', h.name, 'date', r.slot_date, 'slot', r.slot, 'seat', r.seat) order by r.slot_date, r.slot), '[]'::json)
             from library_resv r join library_halls h on h.id = r.hall_id where r.student_id = sid),
    'loans', (select coalesce(json_agg(json_build_object('id', id, 'title', title, 'borrowed', borrowed, 'due', due, 'renewed', renewed) order by due), '[]'::json) from loans where student_id = sid),
    'wallet', (select json_build_object('balance', coalesce(sum(amount), 0),
                 'tx', (select coalesce(json_agg(json_build_object('date', tx_date, 'descr', descr, 'amount', amount) order by tx_date desc, id desc), '[]'::json)
                        from (select * from wallet_tx where student_id = sid order by tx_date desc, id desc limit 15) t))
               from wallet_tx where student_id = sid),
    'offered', (select coalesce(json_agg(json_build_object('id', c.id, 'code', c.code, 'name', c.name, 'credit', c.credit, 'akts', c.akts, 'type', c.type,
                  'instructor', i.title || ' ' || i.name, 'quota', c.quota,
                  'enrolled', c.enrolled + (select count(*) from registrations rg where rg.course_id = c.id),
                  'selected', exists (select 1 from registrations rg where rg.course_id = c.id and rg.student_id = sid),
                  'status', (select rg.status from registrations rg where rg.course_id = c.id and rg.student_id = sid)) order by c.id), '[]'::json)
                from courses c join instructors i on i.id = c.instructor_id
                where c.term = '2026-2027 Bahar' and (c.department_id is null or c.department_id = did)),
    'jobs', (select coalesce(json_agg(json_build_object('id', j.id, 'company', j.company, 'title', j.title, 'kind', j.kind, 'city', j.city, 'deadline', j.deadline,
                  'description', j.description, 'applied', exists (select 1 from applications a where a.job_id = j.id and a.student_id = sid)) order by j.deadline), '[]'::json) from jobs j),
    'messages', (select coalesce(json_agg(json_build_object('id', id, 'sender', sender, 'subject', subject, 'body', body, 'sent', sent, 'read', is_read) order by sent desc, id desc), '[]'::json) from messages where student_id = sid),
    'docs', (select coalesce(json_agg(json_build_object('id', id, 'doc_type', doc_type, 'note', note, 'created', created, 'status', status) order by created desc, id desc), '[]'::json) from doc_requests where student_id = sid),
    'dist', (select coalesce(json_agg(json_build_object('course_id', q.course_id, 'bins', json_build_array(q.b0, q.b1, q.b2, q.b3, q.b4, q.b5))), '[]'::json)
             from (select gg.course_id,
                     count(*) filter (where gg.sc < 50) b0, count(*) filter (where gg.sc >= 50 and gg.sc < 60) b1,
                     count(*) filter (where gg.sc >= 60 and gg.sc < 70) b2, count(*) filter (where gg.sc >= 70 and gg.sc < 80) b3,
                     count(*) filter (where gg.sc >= 80 and gg.sc < 90) b4, count(*) filter (where gg.sc >= 90) b5
                   from (select course_id, ybst_score(midterm, final) sc from grades
                         where course_id in (select course_id from grades where student_id = sid)) gg
                   group by gg.course_id) q)
  );
end $$;

create function ybst_action(p_no text, p_pin text, p_kind text, p_id int, p_text text) returns json
language plpgsql security definer set search_path = public as $$
declare sid int; rid int; nd date; c record;
begin
  select id into sid from students where student_no = p_no and pin = p_pin;
  if sid is null then return null; end if;
  if p_kind = 'reg' then
    if exists (select 1 from registrations where student_id = sid and course_id = p_id) then
      delete from registrations where student_id = sid and course_id = p_id; return json_build_object('on', false);
    end if;
    select quota, enrolled + (select count(*) from registrations where course_id = p_id) as cnt into c from courses where id = p_id;
    if c.cnt >= c.quota then return json_build_object('error', 'Kontenjan dolu'); end if;
    insert into registrations (student_id, course_id) values (sid, p_id); return json_build_object('on', true);
  elsif p_kind = 'job' then
    if exists (select 1 from applications where student_id = sid and job_id = p_id) then
      delete from applications where student_id = sid and job_id = p_id; return json_build_object('on', false);
    end if;
    insert into applications values (sid, p_id); return json_build_object('on', true);
  elsif p_kind = 'doc' then
    insert into doc_requests (student_id, doc_type, note) values (sid, split_part(p_text, '|', 1), nullif(split_part(p_text, '|', 2), '')) returning id into rid;
    return json_build_object('id', rid, 'doc_type', split_part(p_text, '|', 1), 'note', split_part(p_text, '|', 2), 'created', current_date, 'status', 'Hazırlanıyor');
  elsif p_kind = 'resv' then
    if (select count(*) from library_resv where student_id = sid and slot_date >= current_date) >= 3 then return json_build_object('error', 'En fazla 3 aktif rezervasyon yapabilirsiniz'); end if;
    insert into library_resv (student_id, hall_id, slot_date, slot, seat)
      values (sid, p_id, split_part(p_text, '|', 1)::date, split_part(p_text, '|', 2), split_part(p_text, '|', 3)) returning id into rid;
    return json_build_object('id', rid);
  elsif p_kind = 'resv_del' then
    delete from library_resv where id = p_id and student_id = sid; return json_build_object('ok', true);
  elsif p_kind = 'read' then
    update messages set is_read = true where id = p_id and student_id = sid; return json_build_object('ok', true);
  elsif p_kind = 'renew' then
    update loans set due = due + 14, renewed = true where id = p_id and student_id = sid and not renewed returning due into nd;
    if nd is null then return json_build_object('error', 'Bu kitabın süresi daha önce uzatılmış'); end if;
    return json_build_object('due', nd);
  end if;
  return null;
end $$;

grant execute on function ybst_extra(text, text) to anon;
grant execute on function ybst_action(text, text, text, int, text) to anon;
