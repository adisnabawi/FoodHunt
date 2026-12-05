Rails.application.config.filter_parameters += [
  :passw, :email, /\A(lat|lng)\z/, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc
]
