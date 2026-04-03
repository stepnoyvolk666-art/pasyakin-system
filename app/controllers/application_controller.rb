class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_locale

  helper_method :current_master

  private

  def set_locale
    I18n.locale = session[:locale] || I18n.default_locale
  end

  def current_master
    @current_master ||= Master.find_by(id: session[:master_id])
  end
end
