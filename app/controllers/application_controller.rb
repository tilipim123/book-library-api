class ApplicationController < ActionController::Base
  # Desabilita CSRF apenas para API endpoints
  protect_from_forgery with: :null_session, if: -> { request.format.json? }
  
  rescue_from StandardError, with: :handle_standard_error

  private

  def handle_standard_error(exception)
    Rails.logger.error("Unexpected error: #{exception.class} - #{exception.message}")
    Rails.logger.error(exception.backtrace.join("\n"))
    
    respond_to do |format|
      format.html { render plain: "An error occurred", status: :internal_server_error }
      format.json { 
        render json: {
          error: 'Internal server error',
          message: 'An unexpected error occurred'
        }, status: :internal_server_error
      }
    end
  end
end
