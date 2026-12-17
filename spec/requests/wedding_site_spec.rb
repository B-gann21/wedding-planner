require "rails_helper"

RSpec.describe "Wedding site", type: :request do
  let(:password) { "a-long-password" }
  let(:guest) { User.create!(email: "guest@example.test", password: password) }
  let(:admin) { User.create!(email: "admin@example.test", password: password, role: :admin) }
  let(:planner) { User.create!(email: "planner@example.test", password: password, role: :planner) }
  let(:attributes) do
    { title: "Welcome", body: "Join us", location: "Garden",
      wedding_at: "2030-06-02 12:00", wedding_ends_at: "2030-06-02 14:00",
      rehearsal_at: "2030-06-01 12:00", rehearsal_ends_at: "2030-06-01 13:00" }
  end

  def sign_in(user)
    post sign_in_path, params: { email: user.email, password: password }
  end

  it "requires sign in and never permits public role assignment" do
    get root_path
    expect(response).to redirect_to(sign_in_path)
    post sign_up_path, params: { user: { email: "new@example.test", password: password, password_confirmation: password, role: "admin" } }
    expect(User.find_by!(email: "new@example.test")).to be_guest
  end

  it "rejects invalid credentials and prohibits guests from managing content or accounts" do
    post sign_in_path, params: { email: guest.email, password: "wrong" }
    expect(response).to have_http_status(:unprocessable_content)
    sign_in(guest)
    post wedding_posts_path, params: { wedding_post: attributes }
    expect(response).to have_http_status(:forbidden)
    get users_path
    expect(response).to have_http_status(:forbidden)
  end

  it "lets a planner create multiple posts and lets guests browse the feed and download calendars" do
    sign_in(planner)
    photo = Rack::Test::UploadedFile.new(Rails.root.join("public/icon.png"), "image/png")
    post wedding_posts_path, params: { wedding_post: attributes.merge(photo: photo) }
    expect(response).to redirect_to(root_path)
    expect(WeddingPost.first.photo).to be_attached
    wedding = WeddingPost.first
    post wedding_posts_path, params: { wedding_post: { title: "Travel update", body: "Arrival information" } }
    expect(response).to redirect_to(root_path)
    expect(WeddingPost.count).to eq(2)
    delete sign_out_path
    sign_in(guest)
    get root_path
    expect(response.body).to include("Welcome", "Travel update", "Garden", "Google Calendar", "Apple Calendar")
    patch wedding_post_path(wedding), params: { wedding_post: { title: "Not allowed" } }
    expect(response).to have_http_status(:forbidden)
    get calendar_wedding_post_path(wedding, event: "wedding", format: :ics)
    expect(response.body).to include("BEGIN:VCALENDAR", "LOCATION:Garden", "DTSTART:20300602T120000Z")
    get calendar_wedding_post_path(wedding, event: "other", format: :ics)
    expect(response).to have_http_status(:not_found)
    get calendar_wedding_post_path(WeddingPost.find_by!(title: "Travel update"), event: "wedding", format: :ics)
    expect(response).to have_http_status(:not_found)
  end

  it "allows the couple to update and delete individual posts and validates event times" do
    post_record = WeddingPost.create!(attributes)
    couple = User.create!(email: "couple@example.test", password: password, role: :couple)
    sign_in(couple)
    patch wedding_post_path(post_record), params: { wedding_post: { wedding_ends_at: "2029-01-01 12:00" } }
    expect(response).to have_http_status(:unprocessable_content)
    patch wedding_post_path(post_record), params: { wedding_post: { title: "Updated" } }
    expect(post_record.reload.title).to eq("Updated")
    delete wedding_post_path(post_record)
    expect(WeddingPost.count).to eq(0)
  end

  it "escapes calendar fields and rejects invalid photo types" do
    sign_in(planner)
    photo = Rack::Test::UploadedFile.new(Rails.root.join("public/robots.txt"), "text/plain")
    post wedding_posts_path, params: { wedding_post: attributes.merge(photo: photo) }
    expect(response).to have_http_status(:unprocessable_content)
    post wedding_posts_path, params: { wedding_post: attributes.merge(location: "Garden\\path, east; lawn\r\nBEGIN:VEVENT") }
    post_record = WeddingPost.last
    get calendar_wedding_post_path(post_record, event: "rehearsal", format: :ics)
    expect(response.body).to include('LOCATION:Garden\\\\path\, east\; lawn\nBEGIN:VEVENT')
    expect(response.body.scan("BEGIN:VEVENT").length).to eq(2)
    expect(response.body.scan("\r\nBEGIN:VEVENT\r\n").length).to eq(1)
  end

  it "allows administrators to create and update accounts but protects the last administrator" do
    sign_in(admin)
    post users_path, params: { user: { email: "couple@example.test", password: password, password_confirmation: password, role: "couple" } }
    expect(User.find_by!(email: "couple@example.test")).to be_couple
    patch user_path(admin), params: { user: { role: "guest", email: admin.email } }
    expect(admin.reload).to be_admin
    delete user_path(admin)
    expect(User.exists?(admin.id)).to be true
  end
end
