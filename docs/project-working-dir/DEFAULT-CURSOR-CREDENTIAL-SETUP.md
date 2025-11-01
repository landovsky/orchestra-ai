# Quick Setup Guide: Default Cursor Agent Credential

## Problem
When you try to dispatch an agent for an Epic, you get the error:
```
Failed to dispatch agent: Task epic must have a cursor agent credential configured
```

## Quick Fix

### Step 1: Run the Migration
```bash
rails db:migrate
```

### Step 2: Set Your Default Credential

You have two options:

#### Option A: Using the Helper Script (Easiest)
```bash
rails runner script/set_default_cursor_credential.rb
```

Follow the prompts to select your default credential.

#### Option B: Using Rails Console
```bash
rails console
```

Then run:
```ruby
# Find your user
user = User.find_by(email: 'your-email@example.com')

# List your cursor credentials
user.credentials.cursor_agent.each do |cred|
  puts "#{cred.id}: #{cred.name}"
end

# Set the default (use the ID from above)
cursor_cred = user.credentials.cursor_agent.find_by(id: YOUR_CREDENTIAL_ID)
user.update!(default_cursor_agent_credential: cursor_cred)

# Verify it worked
puts "Default credential: #{user.default_cursor_agent_credential.name}"
```

### Step 3: Test It
Create a new Epic and try dispatching an agent. It should now use your default credential automatically!

## How It Works

- When you create an Epic without specifying a credential, it will automatically use your default credential
- You can still override the default by explicitly providing a different credential when creating an Epic
- If you have no default set and don't provide a credential, Epics will be created without credentials (same as before)

## Managing Multiple Credentials

If you have multiple Cursor Agent credentials:
- Set one as your default for everyday use
- You can change your default at any time
- Each Epic can still use a different credential if needed (future feature)

## Checking Your Current Default

In Rails console:
```ruby
user = User.find_by(email: 'your-email@example.com')
if user.default_cursor_agent_credential
  puts "Current default: #{user.default_cursor_agent_credential.name}"
else
  puts "No default credential set"
end
```

## Removing Your Default

If you want to remove the default credential:

Using the script:
```bash
rails runner script/set_default_cursor_credential.rb
# Select option 0 when prompted
```

Or in Rails console:
```ruby
user = User.find_by(email: 'your-email@example.com')
user.update!(default_cursor_agent_credential: nil)
```
