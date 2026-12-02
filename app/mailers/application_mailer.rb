# frozen_string_literal: true

# Clase base para el envio de correos del sistema.
class ApplicationMailer < ActionMailer::Base
  default from: 'from@example.com'
  layout 'mailer'
end
