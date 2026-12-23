# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Reset courses
# Course.destroy_all

# Create a sample course - Agonistico (Lunedì, Martedì, Mercoledì, Giovedì, Venerdì)
course_agonistico = Course.find_or_create_by!(name: "Corso Agonistico") do |c|
  c.start_time = "18:30"
  c.end_time = "20:00"
  c.description = "Corso dedicato a chi vuole competere a livello agonistico, con allenamenti intensivi e focus sulla tecnica avanzata."
  c.monday = true
  c.tuesday = true
  c.wednesday = true
  c.thursday = true
  c.friday = true
end

# Amatori Pomeridiani (Lunedì, Mercoledì, Venerdì)
course_amatori_pomeridiani = Course.find_or_create_by!(name: "Corso Amatori Pomeridiani") do |c|
  c.start_time = "13:00"
  c.end_time = "14:00"
  c.description = "Corso dedicato a chi vuole praticare la boxe a livello amatoriale, con allenamenti più leggeri e focus sul fitness e divertimento."
  c.monday = true
  c.tuesday = false
  c.wednesday = true
  c.thursday = false
  c.friday = true
end

# Amatori Prepugilistico bambini (Martedì, Giovedì)
course_amatori_prepugilistico = Course.find_or_create_by!(name: "Corso Amatori Prepugilistico") do |c|
  c.start_time = "17:30"
  c.end_time = "18:30"
  c.description = "Corso amatoriale dedicato ai bambini (6-13 anni), con allenamenti adatti alla loro età e focus sulla tecnica di base e divertimento."
  c.monday = false
  c.tuesday = true
  c.wednesday = false
  c.thursday = true
  c.friday = false
end

# Amatori Giovani (Lunedì, Mercoledì, Venerdì)
course_amatori_giovani = Course.find_or_create_by!(name: "Corso Amatori Giovani") do |c|
  c.start_time = "17:00"
  c.end_time = "18:30"
  c.description = "Corso dedicato a giovani atleti amatori, con allenamenti adatti alla loro età e focus sulla tecnica di base e divertimento."
  c.monday = true
  c.tuesday = false
  c.wednesday = true
  c.thursday = false
  c.friday = true
end

# Amatori Serali (Lunedì, Mercoledì, Venerdì)
course_amatori_serali = Course.find_or_create_by!(name: "Corso Amatori Serali") do |c|
  c.start_time = "20:00"
  c.end_time = "21:00"
  c.description = "Corso dedicato a chi vuole praticare la boxe a livello amatoriale, con allenamenti più leggeri e focus sul fitness e divertimento."
  c.monday = true
  c.tuesday = false
  c.wednesday = true
  c.thursday = false
  c.friday = true
end

# Create a sample user
user = User.find_or_create_by!(email: "atleta@example.com") do |u|
  u.password = "password123"
  u.password_confirmation = "password123"
end

# Create profile for the user
profile = Profile.find_or_create_by!(user: user) do |p|
  p.first_name = "Mario"
  p.last_name = "Rossi"
  p.profile_type = :atleta_agonista
end

# Create athlete details for the profile
athlete_detail = AthleteDetail.find_or_create_by!(profile: profile) do |ad|
  ad.fpi_card_id = "TESS12345"
  ad.wins = 5
  ad.draws = 1
  ad.losses = 2
  ad.weight = 75.5
  ad.category = "Pesi Medi"
end

# Enroll the profile in the course
enrollment = Enrollment.find_or_create_by!(profile: profile, course: course_agonistico) do |e|
  e.start_date = Date.today
  e.end_date = Date.today + 1.year
  e.status = :attivo
end

# Gym Info
GymInfo.find_or_initialize_by(singleton: true) do |g|
  g.gym_name = "ASD Boxe Piacenza"
  g.gym_address = "Via Fratelli Alberici"
  g.gym_subaddress = "Palazzetto dello sport"
  g.zip_code = "29121"
  g.city = "Piacenza"
  g.registered_office_address = "Via S. Giuseppe, 38, 29122 Piacenza PC"
  g.mobile_phone = "+393384105112"
  g.info_email = "info.boxepiacenzacr@gmail.com"
  g.vat_number = "12345678901"
  g.fiscal_code = "1234567910"
end.save!

admin_email = ENV.fetch("ADMIN_EMAIL", "admin@boxepiacenza.it")
admin_password = ENV.fetch("ADMIN_PASSWORD", "CambiamiSubito123!")

admin_user = User.find_or_create_by!(email: admin_email) do |u|
  u.password = admin_password
  u.password_confirmation = admin_password
end

Profile.find_or_create_by!(user: admin_user) do |p|
  p.first_name = "Admin"
  p.last_name = "Boxe Piacenza"
  p.profile_type = :admin
end
