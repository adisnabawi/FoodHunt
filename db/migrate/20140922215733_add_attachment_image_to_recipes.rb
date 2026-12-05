# Originally created Paperclip columns. Images now live in Active Storage;
# these columns are kept so existing data is not lost.
class AddAttachmentImageToRecipes < ActiveRecord::Migration[4.2]
  def change
    add_column :recipes, :image_file_name, :string
    add_column :recipes, :image_content_type, :string
    add_column :recipes, :image_file_size, :integer
    add_column :recipes, :image_updated_at, :datetime
  end
end
