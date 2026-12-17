class CreateDemoRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :demo_runs do |t|
      t.datetime :processed_at
      t.timestamps
    end
  end
end
