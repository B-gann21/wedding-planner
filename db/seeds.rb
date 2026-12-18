# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

emails = ["brylan.gannon112@gmail.com", "1616polaris@gmail.com"]
brylans_password = ENV.fetch("BRYLANS_PASSWORD", "password")
riannons_password = ENV.fetch("RHIANNON'S_PASSWORD", "password")
passwords = [brylans_password, riannons_password]

emails.each_with_index do |email, i|
  user = User.find_by(email:)
  next if user

  User.create!(
    email: email,
    password: passwords[i],
    password_confirmation: passwords[i],
    role: :admin
  )
end
