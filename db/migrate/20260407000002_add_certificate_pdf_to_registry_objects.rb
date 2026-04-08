class AddCertificatePdfToRegistryObjects < ActiveRecord::Migration[8.1]
  def change
    add_column :registry_objects, :certificate_pdf_path, :string
  end
end
