class CreateHomepageTokens < ActiveRecord::Migration[8.1]
  def change
    create_table :homepage_tokens do |t|
      t.references :workspace, null: false, foreign_key: true, index: false
      t.string :name, null: false
      t.string :token_digest, null: false
      t.string :time_zone, null: false
      t.timestamps
    end

    add_index :homepage_tokens, %i[workspace_id name], unique: true
    add_index :homepage_tokens, :token_digest, unique: true
  end
end
