# Default Cursor Agent Credential for Users

## Overview

This feature allows users to set a default Cursor Agent credential that will be automatically used when creating Epics, preventing the "Task epic must have a cursor agent credential configured" error.

## Problem Solved

Previously, when creating an Epic, if no `cursor_agent_credential_id` was provided, the Epic would be created without a credential. This caused issues when trying to dispatch agents, resulting in the error: "Failed to dispatch agent: Task epic must have a cursor agent credential configured".

## Solution

Users can now set a default Cursor Agent credential at the User level. When creating an Epic:
1. If a `cursor_agent_credential_id` is explicitly provided, it will be used
2. If no credential is provided, the user's default credential will be used
3. If no credential is provided and no default is set, the Epic will be created without a credential (maintaining backward compatibility)

## Database Changes

### Migration: `AddDefaultCursorAgentCredentialToUsers`

Adds `default_cursor_agent_credential_id` to the `users` table:

```ruby
class AddDefaultCursorAgentCredentialToUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference :users, :default_cursor_agent_credential,
                  foreign_key: { to_table: :credentials }, null: true
  end
end
```

## Model Changes

### User Model

Added association:
```ruby
belongs_to :default_cursor_agent_credential, class_name: 'Credential', optional: true
```

## Business Logic Changes

### `Epics::Services::CreateFromManualSpec`

Updated to automatically use the user's default credential when none is provided:

```ruby
def execute
  ActiveRecord::Base.transaction do
    # Use provided credential or fall back to user's default
    credential_id = cursor_agent_credential_id || user.default_cursor_agent_credential_id

    # Create the Epic
    epic = Epic.create!(
      # ... other attributes ...
      cursor_agent_credential_id: credential_id,
      # ...
    )
    # ...
  end
end
```

## Helper Script

A helper script is provided to set the default credential for a user:

```bash
rails runner script/set_default_cursor_credential.rb
```

The script will:
1. Prompt for user email
2. Display all cursor agent credentials for that user
3. Allow selection of a default credential
4. Update the user's default_cursor_agent_credential

## Usage Examples

### Setting a Default Credential (Rails Console)

```ruby
user = User.find_by(email: 'user@example.com')
cursor_cred = user.credentials.cursor_agent.first
user.update!(default_cursor_agent_credential: cursor_cred)
```

### Creating an Epic with Default Credential

```ruby
# User has default credential set
outcome = Epics::Services::CreateFromManualSpec.run(
  user: user,
  repository: repository,
  tasks_json: tasks.to_json,
  base_branch: 'main'
  # cursor_agent_credential_id not provided - will use default
)

# Epic will have the user's default credential
outcome.result[:epic].cursor_agent_credential_id == user.default_cursor_agent_credential_id # => true
```

### Overriding Default Credential

```ruby
# User has default credential set, but we want to use a different one
override_cred = user.credentials.cursor_agent.where(name: 'Special Cursor').first

outcome = Epics::Services::CreateFromManualSpec.run(
  user: user,
  repository: repository,
  tasks_json: tasks.to_json,
  base_branch: 'main',
  cursor_agent_credential_id: override_cred.id  # Explicit credential overrides default
)

# Epic will have the override credential, not the default
outcome.result[:epic].cursor_agent_credential_id == override_cred.id # => true
```

## Testing

### RSpec Tests Added

1. **User Model Specs** (`spec/models/user_spec.rb`)
   - Association test for `default_cursor_agent_credential`
   - Tests for setting and updating default credential

2. **CreateFromManualSpec Interaction Specs** (`spec/interactions/epics/create_from_manual_spec_spec.rb`)
   - Uses default credential when not explicitly provided
   - Allows explicit credential to override default
   - Creates epic without credential when none provided and no default set

### Running Tests

```bash
# Run all specs
bundle exec rspec

# Run specific spec files
bundle exec rspec spec/models/user_spec.rb
bundle exec rspec spec/interactions/epics/create_from_manual_spec_spec.rb
```

## Migration Steps

1. Run the migration:
   ```bash
   rails db:migrate
   ```

2. (Optional) Set default credentials for existing users:
   ```bash
   rails runner script/set_default_cursor_credential.rb
   ```

## Future Enhancements

Potential UI improvements (not implemented in this task):
- Add a UI in the user settings to select default credential
- Show current default credential in the Epic creation form
- Add an option to change the credential when creating an Epic
- Display which credential will be used when creating an Epic

## Design Decision: Multiple Credentials vs Single Credential

We chose to support multiple cursor agent credentials with a default selection rather than limiting to a single credential because:

1. **Flexibility**: Users may have different credentials for different purposes (e.g., development vs production)
2. **Team Scenarios**: Users might manage credentials for different teams or projects
3. **Future-Proof**: Easier to add per-Epic credential selection later
4. **Backward Compatibility**: Doesn't require migration of existing multi-credential setups

The default credential approach provides a good balance between convenience (auto-selecting a credential) and flexibility (allowing multiple credentials and overrides).
