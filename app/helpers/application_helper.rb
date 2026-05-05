module ApplicationHelper
  def asset_path(filename)
    # Return a placeholder path if asset not found
    "/assets/#{filename}"
  end

  def rails_storage_proxy_url(active_storage_attachment, options = {})
    return nil unless active_storage_attachment&.present?

    # Get the blob from the attachment
    blob = active_storage_attachment.is_a?(ActiveStorage::Attachment) ? active_storage_attachment.blob : active_storage_attachment

    # Use url_for to get the correct URL for the blob
    # This works for both Disk and S3 services
    Rails.application.routes.url_helpers.url_for(blob)
  end
end
