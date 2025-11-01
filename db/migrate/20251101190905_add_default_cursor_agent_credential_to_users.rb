class AddDefaultCursorAgentCredentialToUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference :users, :default_cursor_agent_credential, foreign_key: { to_table: :credentials }, null: true
  end
end
