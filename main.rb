#!/usr/bin/env ruby
# frozen_string_literal: true

require 'fileutils'
require 'openssl'
require 'securerandom'

bindings_dir = File.expand_path('../../bindings/ruby', __dir__)
$LOAD_PATH.unshift(bindings_dir) unless $LOAD_PATH.include?(bindings_dir)

require 'mdk_uniffi'

DEFAULT_RELAYS = [
  'wss://relay.damus.io',
  'wss://relay.arx-ccn.com'
].freeze

db_path = File.expand_path('tmp/mdk_ruby_example.db', __dir__)
FileUtils.mkdir_p(File.dirname(db_path))
mdk = MdkUniffi::new_mdk(db_path)

key = OpenSSL::PKey::EC.generate('secp256k1')
priv_hex = key.private_key.to_s(16).rjust(64, '0')
pub_bytes =
  if key.public_key.respond_to?(:to_octet_string)
    key.public_key.to_octet_string(:uncompressed)
  else
    key.public_key.to_bn.to_s(2)
  end
pub_hex = pub_bytes[1, 32].unpack1('H*')

puts "Generated Nostr key pair"
puts "  secret (hex): #{priv_hex}"
puts "  public (hex): #{pub_hex}"

puts "\nCreating key package for relays:"
p DEFAULT_RELAYS

result = mdk.create_key_package_for_event(pub_hex, DEFAULT_RELAYS)
puts "\nKey package:"
puts result.key_package
puts "\nTags:"
p result.tags