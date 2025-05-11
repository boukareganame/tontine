class UsersController < ApplicationController
    #skip_before_action :authenticate_user!, only: [:new, :create]
    before_action :set_user, only: [:show, :edit, :update]
    
    def new
      @user = User.new
    end
    
    def create
      @user = User.new(user_params)
      
      if @user.save
        session[:user_id] = @user.id
        redirect_to dashboard_path, notice: "Compte créé avec succès!"
      else
        render :new
      end
    end
    
    def show
    end
    
    def edit
    end
    
    def update
      if @user.update(user_params)
        redirect_to @user, notice: "Votre profil a été mis à jour avec succès!"
      else
        render :edit
      end
    end
    
    private
    
    def set_user
      @user = User.find(params[:id])
    end
    
    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation, :full_name, :phone_number)
    end
  end