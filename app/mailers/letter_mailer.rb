class LetterMailer < ApplicationMailer
  def future_letter(letter)
    @letter = letter
    locale = @letter.language.presence || I18n.default_locale

    headers["X-Letter-ID"] = @letter.id.to_s

    I18n.with_locale(locale) do
      @written_date = I18n.l((@letter.created_at || Time.current).to_date, format: :long)

      if @letter.to_other_recipient?
        @letter_url = "#{app_base_url}/letters/shared/#{@letter.recipient_access_token}"
        @sender_display = @letter.sender_name.presence || t("mailers.future_letter.anonymous_sender")
        subject = t("mailers.future_letter.recipient_subject", sender: @sender_display, date: @written_date)
      else
        @letter_url = "#{app_base_url}/letters/#{@letter.signed_id}"
        subject = t("mailers.future_letter.subject", date: @written_date)
      end

      mail(
        to: @letter.delivery_email,
        subject: subject,
        tags: [
          { name: "letter_id", value: @letter.id.to_s },
          { name: "email_type", value: "future_letter" }
        ]
      )
    end
  end

  def stamped_confirmation(letter)
    @letter = letter
    @time_echo_url = "#{app_base_url}/"
    locale = @letter.language.presence || I18n.default_locale

    headers["X-Letter-ID"] = @letter.id.to_s

    I18n.with_locale(locale) do
      @recipient_display = @letter.recipient_name.presence || @letter.recipient_email
      subject = if @letter.to_other_recipient?
        t("mailers.stamped_confirmation.recipient_subject", recipient: @recipient_display, title: @letter.title)
      else
        t("mailers.stamped_confirmation.subject", title: @letter.title)
      end

      mail(
        to: @letter.email,
        subject: subject,
        tags: [
          { name: "letter_id", value: @letter.id.to_s },
          { name: "email_type", value: "stamped_confirmation" }
        ]
      )
    end
  end
end
