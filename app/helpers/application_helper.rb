module ApplicationHelper
  def asset_path(filename)
    # Return a placeholder path if asset not found
    "/assets/#{filename}"
  end

  def rails_storage_proxy_url(active_storage_attachment, options = {})
    return nil unless active_storage_attachment&.present?

    # Get the blob from the attachment
    blob = active_storage_attachment.is_a?(ActiveStorage::Attachment) ? active_storage_attachment.blob : active_storage_attachment

    # Use rails_blob_path for ActiveStorage blob to get correct URL
    # rails_blob_path uses the active_storage.blobs.proxy route which works for both Disk and S3
    Rails.application.routes.url_helpers.rails_blob_path(blob, only_path: true)
  end
end
