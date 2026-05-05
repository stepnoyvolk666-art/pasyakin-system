module ApplicationHelper
  def asset_path(filename)
    # Return a placeholder path if asset not found
    "/assets/#{filename}"
  end

  def rails_storage_proxy_url(active_storage_attachment, options = {})
    return nil unless active_storage_attachment&.present?

    # Get the blob from the attachment
    blob = active_storage_attachment.is_a?(ActiveStorage::Attachment) ? active_storage_attachment.blob : active_storage_attachment

    # Use polymorphic_url for ActiveStorage blob to get correct URL
    # polymorphic_url handles both Disk and S3 services
    Rails.application.routes.url_helpers.polymorphic_url(blob, only_path: true)
  end
end
