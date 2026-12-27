class LetterMailer < ApplicationMailer
  helper :mailer_svg

  def future_letter(letter)
    @letter = letter
    requested_locale = @letter.language.presence || I18n.default_locale
    @email_template = EmailTemplateResolver.call(@letter, locale: requested_locale)
    locale = @email_template&.locale.presence || requested_locale

    headers["X-Letter-ID"] = @letter.id.to_s

    I18n.with_locale(locale) do
      @written_date = I18n.l((@letter.created_at || Time.current).to_date, format: :long)
      @special_date_title = @letter.special_date&.localized_title(locale)
      @stamp_name = @letter.stamp&.localized_name(locale)

      if @letter.to_other_recipient?
        @letter_url = "#{app_base_url}/letters/shared/#{@letter.recipient_access_token}"
        @sender_display = @letter.sender_name.presence || t("mailers.future_letter.anonymous_sender")
        @recipient_cta_text = @email_template&.cta_text.presence || t("mailers.future_letter.recipient_open_btn")

        subject = if @special_date_title.present?
          t("mailers.future_letter.recipient_special_date_subject", sender: @sender_display, special_date: @special_date_title)
        else
          t("mailers.future_letter.recipient_subject", sender: @sender_display)
        end
      else
        @letter_url = "#{app_base_url}/letters/#{@letter.signed_id}"
        fallback_subject = t("mailers.future_letter.subject", date: @written_date)
        subject = @email_template&.subject.presence || fallback_subject
      end

      tags = [
        { name: "letter_id", value: @letter.id.to_s },
        { name: "email_type", value: "future_letter" }
      ]
      if @letter.special_date.present?
        tags << { name: "special_date", value: @letter.special_date.slug }
      end
      if @email_template.present?
        tags << { name: "email_template_id", value: @email_template.id.to_s }
      end

      mail(
        to: @letter.delivery_email,
        subject: subject,
        tags: tags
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
      @special_date_title = @letter.special_date&.localized_title(locale)
      @stamp_name = @letter.stamp&.localized_name(locale)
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
