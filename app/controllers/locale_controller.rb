class LocaleController < ApplicationController
  def switch
    locale = params[:locale]
    
    if %w[ru en].include?(locale)
      session[:locale] = locale
      I18n.locale = locale.to_sym
    end
    
    redirect_back fallback_location: root_path
  end
end
