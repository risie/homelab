# The state holds the cluster's root keys, so it is only ever written encrypted.
variable "state_passphrase" {
  description = "Encrypts the state. Lose it and the state is lost too"
  type        = string
  sensitive   = true
}

terraform {
  encryption {
    key_provider "pbkdf2" "passphrase" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "this" {
      keys = key_provider.pbkdf2.passphrase
    }

    state {
      method   = method.aes_gcm.this
      enforced = true
    }

    plan {
      method   = method.aes_gcm.this
      enforced = true
    }
  }
}
