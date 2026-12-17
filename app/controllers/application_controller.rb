class ApplicationController < ActionController::Base
  before_action :require_login
  helper_method :current_user

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def require_login
    redirect_to sign_in_path, alert: "Please sign in first." unless current_user
  end

  def require_admin
    head :forbidden unless current_user&.admin?
  end

  def require_wedding_manager
    head :forbidden unless current_user&.can_manage_wedding?
  end
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
end
