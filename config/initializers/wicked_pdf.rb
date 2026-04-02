# WickedPDF configuration
WickedPdf.configure do |config|
  if Rails.env.production?
    config.wkhtmltopdf = '/usr/bin/wkhtmltopdf'
  else
    config.wkhtmltopdf = Gem.bin_path('wkhtmltopdf-binary', 'wkhtmltopdf')
  end
  
  config.default_options = {
    encoding: "UTF-8",
    page_size: 'A4',
    margin: { top: 10, bottom: 10, left: 10, right: 10 },
    quiet: true,
    javascript_delay: 1000
  }
end
