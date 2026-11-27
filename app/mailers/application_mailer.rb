class ApplicationMailer < ActionMailer::Base
  default from: "AutoMarket <no-reply@automarket.local>"
  layout "mailer"
  helper :application
end
