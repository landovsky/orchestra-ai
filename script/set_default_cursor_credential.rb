#!/usr/bin/env ruby
# Script to set the default cursor agent credential for a user
# Usage: rails runner script/set_default_cursor_credential.rb

require 'io/console'

puts "=== Set Default Cursor Agent Credential ==="
puts

# Get user email
print "Enter user email: "
email = gets.chomp

user = User.find_by(email: email)
unless user
  puts "? User not found with email: #{email}"
  exit 1
end

puts "? Found user: #{user.email}"
puts

# Get cursor credentials for this user
cursor_credentials = user.credentials.cursor_agent

if cursor_credentials.empty?
  puts "? No cursor agent credentials found for this user."
  puts "Please create a cursor agent credential first."
  exit 1
end

# Display available credentials
puts "Available Cursor Agent Credentials:"
cursor_credentials.each_with_index do |cred, index|
  default_marker = user.default_cursor_agent_credential_id == cred.id ? " [CURRENT DEFAULT]" : ""
  puts "  #{index + 1}. #{cred.name} (ID: #{cred.id})#{default_marker}"
end
puts

# Get selection
print "Select credential number (or 0 to remove default): "
selection = gets.chomp.to_i

if selection == 0
  user.update!(default_cursor_agent_credential: nil)
  puts "? Default cursor agent credential removed."
elsif selection > 0 && selection <= cursor_credentials.length
  selected_credential = cursor_credentials[selection - 1]
  user.update!(default_cursor_agent_credential: selected_credential)
  puts "? Default cursor agent credential set to: #{selected_credential.name}"
else
  puts "? Invalid selection."
  exit 1
end

puts
puts "Current configuration:"
if user.default_cursor_agent_credential
  puts "  Default Credential: #{user.default_cursor_agent_credential.name}"
else
  puts "  Default Credential: None (must specify when creating epics)"
end
