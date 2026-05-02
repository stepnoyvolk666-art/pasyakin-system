module ApplicationHelper
  def asset_path(filename)
    # Return a placeholder path if asset not found
    "/assets/#{filename}"
  end

  def rails_storage_proxy_url(active_storage_attachment, options = {})
    return nil unless active_storage_attachment&.present?

    # Get the blob from the attachment
    blob = active_storage_attachment.is_a?(ActiveStorage::Attachment) ? active_storage_attachment.blob : active_storage_attachment

    # Handle variant for resizing
    variant = options[:variant]
    if variant
      # Apply transform to blob
      processed_blob = blob.processed
      # Apply resize variant
      processed_blob = processed_blob.variant(variant) if variant
      blob = processed_blob
    end

    # Generate direct URL to MinIO using service
    # Use expires_in: 5.minutes for temporary access
    # Pass blob.filename directly (it's already ActiveStorage::Filename)
    blob.service.url(
      blob.key,
      expires_in: 5.minutes,
      filename: blob.filename,
      disposition: :inline,
      content_type: blob.content_type
    )
  end
end
