# Active Record Encryption Configuration
Rails.application.config.active_record.encryption.primary_key = ENV.fetch('ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY', '9RFKsoQVupJuzI2NQOS7kfHxmP4W7T1v')
Rails.application.config.active_record.encryption.deterministic_key = ENV.fetch('ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY', 'oOy17s6IG8lZ8EdieFQFVPnVizRlL5AX')
Rails.application.config.active_record.encryption.key_derivation_salt = ENV.fetch('ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT', 'LWdnzmzzF99YO28GkZecPPpD3xYXHCUz')
