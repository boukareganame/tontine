class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "Tontine Faso <no-reply@tontine-faso.local>")
  layout "mailer"
end
