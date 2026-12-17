class WeddingPostsController < ApplicationController
  before_action :require_wedding_manager, except: %i[index calendar]
  before_action :set_post, only: %i[edit update destroy calendar]

  def index
    @posts = WeddingPost.order(created_at: :desc, id: :desc)
  end

  def new
    @post = WeddingPost.new
  end

  def create
    @post = WeddingPost.new(post_params)
    if @post.save
      redirect_to root_path, notice: "Welcome post created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @post.update(post_params)
      redirect_to root_path, notice: "Welcome post updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post.destroy!
    redirect_to root_path, notice: "Welcome post deleted."
  end

  def calendar
    return head :not_found unless @post.calendar_event?(params[:event])

    event = params[:event]
    start_time = @post.public_send("#{event}_at")
    end_time = @post.public_send("#{event}_ends_at")
    escape = lambda do |value|
      value.to_s.gsub(/\r\n|\r|\n|[\\,;]/) do |character|
        character.start_with?("\r", "\n") ? "\\n" : "\\#{character}"
      end
    end
    lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//Wedding Planner//EN", "BEGIN:VEVENT",
             "UID:#{event}-#{@post.id}@wedding-planner", "DTSTAMP:#{@post.updated_at.utc.strftime('%Y%m%dT%H%M%SZ')}",
             "DTSTART:#{start_time.utc.strftime('%Y%m%dT%H%M%SZ')}", "DTEND:#{end_time.utc.strftime('%Y%m%dT%H%M%SZ')}",
             "SUMMARY:#{escape.call(event.capitalize)}", "LOCATION:#{escape.call(@post.location)}",
             "DESCRIPTION:#{escape.call(@post.body)}", "END:VEVENT", "END:VCALENDAR"]
    send_data lines.join("\r\n") + "\r\n", filename: "#{event}.ics", type: "text/calendar; charset=utf-8", disposition: "attachment"
  end

  private

  def set_post
    @post = WeddingPost.find(params[:id])
  end

  def post_params
    params.require(:wedding_post).permit(:title, :body, :location, :wedding_at, :wedding_ends_at, :rehearsal_at, :rehearsal_ends_at, :photo)
  end
end
