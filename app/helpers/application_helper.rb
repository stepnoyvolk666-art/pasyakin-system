module ApplicationHelper
  def asset_path(filename)
    # Return a placeholder path if asset not found
    "/assets/#{filename}"
  end

  def rails_storage_proxy_url(active_storage_attachment, options = {})
    return nil unless active_storage_attachment&.present?

    # Get the blob from the attachment
    blob = active_storage_attachment.is_a?(ActiveStorage::Attachment) ? active_storage_attachment.blob : active_storage_attachment

    # For MinIO direct access, use service.url
    # variant is not supported for direct MinIO URLs
    blob.service.url(
      blob.key,
      expires_in: 5.minutes,
      filename: blob.filename,
      disposition: :inline,
      content_type: blob.content_type
    )
  end

  # Get URL for variant (requires processing through ActiveStorage)
  def rails_blob_url_with_variant(blob, variant)
    return nil unless blob.present?

    # Apply variant to blob
    processed_blob = blob.processed
    processed_blob = processed_blob.variant(variant) if variant

    # Use service.url for direct access
    processed_blob.service.url(
      processed_blob.key,
      expires_in: 5.minutes,
      filename: processed_blob.filename,
      disposition: :inline,
      content_type: processed_blob.content_type
    )
  end

  # Get relative path for blob (for use in img src)
  def rails_blob_path(blob)
    return nil unless blob.present?
    Rails.application.routes.url_helpers.rails_blob_path(blob, only_path: true)
  end

  # Get full URL for blob
  def rails_blob_url(blob)
    return nil unless blob.present?
    Rails.application.routes.url_helpers.rails_blob_url(blob)
  end
end
