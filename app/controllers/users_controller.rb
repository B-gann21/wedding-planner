class UsersController < ApplicationController
  before_action :require_admin
  before_action :set_user, only: %i[edit update destroy]

  def index
    @users = User.order(:email)
  end

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to users_path, notice: "Account created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    attributes = user_params
    attributes = attributes.except(:password, :password_confirmation) if attributes[:password].blank?
    if @user.admin? && attributes[:role].present? && attributes[:role] != "admin" && User.admin.count == 1
      @user.errors.add(:role, "cannot remove the last administrator")
      render :edit, status: :unprocessable_entity
    elsif @user.update(attributes)
      redirect_to users_path, notice: "Account updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user.admin? && User.admin.count == 1
      redirect_to users_path, alert: "Cannot delete the last administrator."
    else
      @user.destroy!
      redirect_to users_path, notice: "Account deleted."
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role)
  end
end
