class AuthController < ApplicationController
  skip_before_action :authorize_request, only: [:signup, :login]
  def signup
    user = User.new(user_params)
    
    if user.save
      token = JsonWebToken.encode(user_id: user.id)
      render json: {
        status: { code: 201, message: 'User created successfully.' },
        data: {
          user: {
            id: user.id,
            email: user.email,
            created_at: user.created_at
          },
          token: token
        }
      }, status: :created
    else
      render json: {
        status: { code: 422, message: "User couldn't be created successfully." },
        errors: user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  def login
    user = User.find_by(email: params[:email])
    
    if user&.authenticate(params[:password])
      SendLoginEmailJob.perform_later(user)
      
      token = JsonWebToken.encode(user_id: user.id)
      render json: {
        status: { code: 200, message: 'Logged in successfully.' },
        data: {
          user: {
            id: user.id,
            email: user.email
          },
          token: token
        }
      }
    else
      render json: {
        status: { code: 401, message: 'Invalid email or password.' }
      }, status: :unauthorized
    end
  end

  # For JWT, logout is handled client-side by removing the token
  def logout
    render json: {
      status: { code: 200, message: 'Logged out successfully.' }
    }
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end