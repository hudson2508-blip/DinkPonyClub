class CreatePonyExpressResponses < ActiveRecord::Migration[8.1]
  def change
    create_table :pony_express_responses do |t|
      t.references :player, null: false, foreign_key: true, index: { unique: true }
      t.string :interest, null: false
      t.boolean :december26, null: false, default: false
      t.boolean :january1, null: false, default: false
      t.boolean :january2, null: false, default: false
      t.string :start_preference, null: false, default: 'either'
      t.timestamps
    end
  end
end
