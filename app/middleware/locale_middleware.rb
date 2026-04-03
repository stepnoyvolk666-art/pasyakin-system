# frozen_string_literal: true

class LocaleMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    request = Rack::Request.new(env)
    
    # Get locale from params, session, or default to 'ru'
    locale = request.params['locale'] || 
             request.session&.dig('locale') || 
             'ru'
    
    # Validate locale
    locale = %w[ru en].include?(locale) ? locale : 'ru'
    
    # Set locale for I18n
    I18n.locale = locale.to_sym
    
    # Store in session
    request.session['locale'] = locale if request.session
    
    status, headers, response = @app.call(env)
    headers
  end
end
