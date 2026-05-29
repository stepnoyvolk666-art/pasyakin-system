class LocaleController < ApplicationController
  def switch
    locale = params[:locale]
    
    if %w[ru en].include?(locale)
      cookies[:locale] = { value: locale, expires: 1.year.from_now }
      I18n.locale = locale.to_sym
    end
    
    redirect_back fallback_location: root_path
  end
end
