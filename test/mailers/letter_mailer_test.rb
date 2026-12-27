require "test_helper"

class LetterMailerTest < ActionMailer::TestCase
  test "future_letter uses letter locale" do
    letter = Letter.new(
      title: "Test",
      email: "user@example.com",
      content: "Hello",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "es"
    )
    letter.save!(validate: false)

    I18n.with_locale(:en) do
      mail = LetterMailer.future_letter(letter)
      assert_equal [ "user@example.com" ], mail.to
      spanish_subject = I18n.with_locale(:es) { I18n.t("mailers.future_letter.subject", date: I18n.l(letter.created_at.to_date, format: :long)) }
      assert_equal spanish_subject, mail.subject
    end
  end

  test "future_letter uses dynamic default from address" do
    letter = Letter.new(
      title: "Test",
      email: "user@example.com",
      content: "Hello",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "en"
    )
    letter.save!(validate: false)

    mail = LetterMailer.future_letter(letter)
    assert_equal [ "no-reply@timeecho.me" ], mail.from
    assert_equal "TimeEcho <no-reply@timeecho.me>", mail[:from].decoded
  end

  test "future_letter dynamically adapts to MAILER_SENDER environment variable" do
    letter = Letter.new(
      title: "Test",
      email: "user@example.com",
      content: "Hello",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "en"
    )
    letter.save!(validate: false)

    original_sender = ENV["MAILER_SENDER"]
    begin
      ENV["MAILER_SENDER"] = "letters@timeecho.me"
      mail = LetterMailer.future_letter(letter)
      assert_equal [ "letters@timeecho.me" ], mail.from
      assert_equal "TimeEcho <letters@timeecho.me>", mail[:from].decoded

      ENV["MAILER_SENDER"] = "TimeEcho Letters <letters@timeecho.me>"
      mail = LetterMailer.future_letter(letter)
      assert_equal [ "letters@timeecho.me" ], mail.from
      assert_equal "TimeEcho Letters <letters@timeecho.me>", mail[:from].decoded
    ensure
      ENV["MAILER_SENDER"] = original_sender
    end
  end

  test "future_letter renders postal layout, truncated excerpt, predictions prompt, and carmine button" do
    long_content = "This is a long archival letter to my future self written during a rainy afternoon. " \
                   "I wonder if you still remember how this season felt and whether all those dreams " \
                   "and career aspirations finally materialized in the timeline."
    letter = Letter.new(
      title: "Letter to Future Me",
      email: "user@example.com",
      content: long_content,
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "en"
    )
    letter.save!(validate: false)

    mail = LetterMailer.future_letter(letter)
    html_body = mail.html_part.body.decoded
    text_body = mail.text_part.body.decoded

    assert_includes html_body, "TimeEcho"
    assert_includes html_body, "btn-carmine"
    assert_includes html_body, "Open My Letter"
    assert_includes text_body, "Open My Letter"
    assert_includes html_body, "View your full letter and compare your past predictions."
    assert_includes text_body, "View your full letter and compare your past predictions."
    assert_includes html_body, "This is a long archival letter"
    assert_includes html_body, "…"
    refute_includes html_body, "materialized in the timeline."
    assert_includes text_body, "This is a long archival letter"
    assert_includes text_body, "…"
    refute_includes text_body, "materialized in the timeline."
  end

  test "stamped_confirmation renders title and button redirecting to TimeEcho without content or archived wording" do
    letter = Letter.new(
      title: "Letter Stamped Test",
      email: "stamped@example.com",
      content: "This is my private secret letter copy",
      deliver_at: 1.year.from_now,
      status: "pending",
      language: "es"
    )
    letter.save!(validate: false)

    mail = LetterMailer.stamped_confirmation(letter)
    assert_equal [ "stamped@example.com" ], mail.to
    assert_equal I18n.t("mailers.stamped_confirmation.subject", title: letter.title), mail.subject
    assert_equal letter.id.to_s, mail.header["X-Letter-ID"].value

    html_body = mail.html_part.body.decoded
    text_body = mail.text_part.body.decoded

    assert_includes html_body, "Letter Stamped Test"
    assert_includes text_body, "Letter Stamped Test"

    refute_includes html_body, "This is my private secret letter copy"
    refute_includes text_body, "This is my private secret letter copy"

    refute_match(/archived|archivad[oa]/i, html_body)
    refute_match(/archived|archivad[oa]/i, text_body)

    refute_match(/class="[^"]*btn-carmine[^"]*"/, html_body)

    assert_match(%r{<a [^>]*href="[^"]*"[^>]*>.*#{Regexp.escape(I18n.t("brand"))}.*#{Regexp.escape(I18n.t("mailers.stamped_confirmation.footer_subtitle"))}.*</a>}m, html_body)
    assert_includes text_body, "http://localhost:3001/"
  end

  test "stamped_confirmation recipient variant goes to sender only without content spoiler" do
    letter = Letter.new(
      title: "Anniversary Surprise",
      email: "sender@example.com",
      recipient_email: "friend@example.com",
      recipient_name: "Elena",
      sender_name: "Mateo",
      content: "Super secret anniversary content that must never leak in confirmation email.",
      deliver_at: 1.year.from_now,
      status: "pending",
      language: "en"
    )
    letter.save!(validate: false)

    mail = LetterMailer.stamped_confirmation(letter)
    assert_equal [ "sender@example.com" ], mail.to
    assert_includes mail.subject, "Elena"
    assert_includes mail.subject, "Anniversary Surprise"

    html_body = mail.html_part.body.decoded
    text_body = mail.text_part.body.decoded
    assert_includes html_body, "Elena"
    assert_includes text_body, "Elena"
    refute_includes html_body, "Super secret anniversary content"
    refute_includes text_body, "Super secret anniversary content"
  end

  test "future_letter recipient variant sends to recipient_email with shared link and no content spoiler in EN and ES" do
    letter = Letter.new(
      title: "Secret Note",
      email: "sender@example.com",
      recipient_email: "friend@example.com",
      recipient_name: "Elena",
      sender_name: nil,
      content: "Hidden surprise message that should stay sealed until the wax seal is broken.",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "en"
    )
    letter.save!(validate: false)

    en_mail = LetterMailer.future_letter(letter)
    assert_equal [ "friend@example.com" ], en_mail.to
    assert_equal "Anonymous sent you a letter", en_mail.subject

    en_html = en_mail.html_part.body.decoded
    en_text = en_mail.text_part.body.decoded
    assert_includes en_html, "/letters/shared/#{letter.recipient_access_token}"
    assert_includes en_text, "/letters/shared/#{letter.recipient_access_token}"
    assert_includes en_html, "Open your letter"
    assert_includes en_html, "Dear Elena,"
    refute_includes en_html, "Hidden surprise message"
    refute_includes en_text, "Hidden surprise message"

    letter.update_columns(language: "es")
    es_mail = LetterMailer.future_letter(letter)
    assert_equal [ "friend@example.com" ], es_mail.to
    assert_equal "Anónimo te envió una carta", es_mail.subject
    assert_includes es_mail.html_part.body.decoded, "Abrir tu carta"
    refute_includes es_mail.html_part.body.decoded, "Hidden surprise message"
  end

  test "future_letter renders personalized English and Spanish Special Date templates" do
    special_date = SpecialDate.create!(
      slug: "mailer-valentines-test",
      title: { "en" => "Valentine's Day", "es" => "Día de San Valentín" },
      description: { "en" => "Celebrate love", "es" => "Celebra el amor" },
      letter_placeholder: { "en" => "Dear love...", "es" => "Querido amor..." },
      category: "celebration",
      icon_svg: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/></svg>',
      default_month: 2,
      default_day: 14,
      position: 10,
      active: true
    )

    special_date.email_templates.create!(
      locale: "en",
      subject: "A letter about love",
      preheader: "Words kept for Valentine's Day",
      heading: "A Valentine's Day letter awaits",
      body: "First paragraph about love.\n\nSecond paragraph to open your letter.",
      cta_text: "Open Valentine's Letter",
      active: true
    )

    special_date.email_templates.create!(
      locale: "es",
      subject: "Una carta sobre el amor",
      preheader: "Palabras guardadas para San Valentín",
      heading: "Una carta de San Valentín te espera",
      body: "Primer párrafo sobre el amor.\n\nSegundo párrafo para abrir tu carta.",
      cta_text: "Abrir carta de San Valentín",
      active: true
    )

    en_letter = Letter.new(
      title: "Valentine Note",
      email: "en_reader@example.com",
      content: "Private English Valentine's letter body.",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "en",
      special_date: special_date
    )
    en_letter.save!(validate: false)

    en_mail = LetterMailer.future_letter(en_letter)
    assert_equal "A letter about love", en_mail.subject
    en_html = en_mail.html_part.body.decoded
    en_text = en_mail.text_part.body.decoded
    assert_includes en_html, "Words kept for Valentine&#39;s Day"
    assert_includes en_html, "A Valentine&#39;s Day letter awaits"
    assert_includes en_html, "First paragraph about love."
    assert_includes en_html, "Open Valentine&#39;s Letter"
    assert_includes en_html, "/letters/#{en_letter.signed_id}"
    assert_includes en_text, "A Valentine's Day letter awaits"
    assert_includes en_text, "Open Valentine's Letter"

    es_letter = Letter.new(
      title: "Nota de San Valentín",
      email: "es_reader@example.com",
      content: "Contenido privado en español.",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "es",
      special_date: special_date
    )
    es_letter.save!(validate: false)

    es_mail = LetterMailer.future_letter(es_letter)
    assert_equal "Una carta sobre el amor", es_mail.subject
    es_html = es_mail.html_part.body.decoded
    es_text = es_mail.text_part.body.decoded
    assert_includes es_html, "Palabras guardadas para San Valentín"
    assert_includes es_html, "Una carta de San Valentín te espera"
    assert_includes es_html, "Primer párrafo sobre el amor."
    assert_includes es_html, "Abrir carta de San Valentín"
    assert_includes es_text, "Abrir carta de San Valentín"
  end

  test "future_letter falls back to English template when localized template is missing, and to generic when none active" do
    special_date = SpecialDate.create!(
      slug: "mailer-fallback-test",
      title: { "en" => "Solstice", "es" => "Solsticio" },
      description: { "en" => "Desc", "es" => "Desc" },
      letter_placeholder: { "en" => "Write...", "es" => "Escribe..." },
      category: "seasonal",
      icon_svg: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/></svg>',
      default_month: 6,
      default_day: 21,
      position: 11,
      active: true
    )

    en_template = special_date.email_templates.create!(
      locale: "en",
      subject: "English Solstice Subject",
      preheader: "English Solstice Preheader",
      heading: "English Solstice Heading",
      body: "English Solstice Body",
      cta_text: "Open Solstice Letter",
      active: true
    )

    letter = Letter.new(
      title: "Solstice Note",
      email: "es_user@example.com",
      content: "Mi carta secreta de solsticio para el futuro.",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "es",
      special_date: special_date
    )
    letter.save!(validate: false)

    fallback_mail = LetterMailer.future_letter(letter)
    assert_equal "English Solstice Subject", fallback_mail.subject
    assert_includes fallback_mail.html_part.body.decoded, "English Solstice Heading"
    assert_includes fallback_mail.html_part.body.decoded, "Open Solstice Letter"

    # Deactivate English template -> must fall back to existing generic Spanish email
    en_template.update!(active: false)
    generic_mail = LetterMailer.future_letter(letter)
    expected_generic_subject = I18n.with_locale(:es) do
      I18n.t("mailers.future_letter.subject", date: I18n.l(letter.created_at.to_date, format: :long))
    end
    assert_equal expected_generic_subject, generic_mail.subject
    assert_includes generic_mail.html_part.body.decoded, "Mi carta secreta de solsticio"
  end

  test "future_letter Special Date template preserves spoiler-free recipient link for third-party letters" do
    special_date = SpecialDate.create!(
      slug: "mailer-birthday-recipient",
      title: { "en" => "Birthday", "es" => "Cumpleaños" },
      description: { "en" => "Desc", "es" => "Desc" },
      letter_placeholder: { "en" => "Write...", "es" => "Escribe..." },
      category: "celebration",
      icon_svg: '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="8"/></svg>',
      default_month: nil,
      default_day: nil,
      position: 12,
      active: true
    )

    special_date.email_templates.create!(
      locale: "en",
      subject: "Happy Birthday — a letter has arrived",
      preheader: "A birthday capsule awaits",
      heading: "A Birthday letter is waiting for you",
      body: "Break the wax seal to read your birthday message.",
      cta_text: "Open Birthday Letter",
      active: true
    )

    letter = Letter.new(
      title: "Birthday Gift",
      email: "sender@example.com",
      recipient_email: "birthday_friend@example.com",
      recipient_name: "Sofia",
      sender_name: "Mateo",
      content: "Top secret birthday surprise body that must not leak.",
      deliver_at: 1.day.ago,
      status: "delivered",
      language: "en",
      special_date: special_date
    )
    letter.save!(validate: false)

    mail = LetterMailer.future_letter(letter)
    assert_equal [ "birthday_friend@example.com" ], mail.to
    assert_equal "Mateo sent you a Birthday letter", mail.subject
    html_body = mail.html_part.body.decoded
    assert_includes html_body, "/letters/shared/#{letter.recipient_access_token}"
    assert_includes html_body, "Dear Sofia,"
    assert_includes html_body, "Mateo sent you a Birthday letter"
    assert_equal 1, html_body.scan("Mateo").size
    assert_includes html_body, "Open Birthday Letter"
    refute_includes html_body, "Top secret birthday surprise body"
  end

  test "future_letter and stamped_confirmation include selected stamp SVG, special date SVG, and localized special date title" do
    category = StampCategory.create!(
      slug: "mailer-test-cat",
      name: { "en" => "Small Things", "es" => "Pequeñas cosas" },
      position: 1,
      active: true
    )
    stamp = category.stamps.create!(
      slug: "mailer-coffee-stamp",
      name: { "en" => "Morning Coffee", "es" => "Café de la mañana" },
      svg_content: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" fill="none" stroke="currentColor"><circle cx="24" cy="24" r="12"/></svg>',
      position: 1,
      active: true
    )
    special_date = SpecialDate.create!(
      slug: "mailer-christmas-visual",
      title: { "en" => "Christmas", "es" => "Navidad" },
      description: { "en" => "Holiday", "es" => "Festividad" },
      letter_placeholder: { "en" => "Write...", "es" => "Escribe..." },
      category: "celebration",
      icon_svg: '<svg viewBox="0 0 56 56" fill="none" xmlns="http://www.w3.org/2000/svg"><path d="M28 10L19 23H37L28 10Z" fill="#6FA384"/></svg>',
      default_month: 12,
      default_day: 25,
      position: 20,
      active: true
    )
    special_date.email_templates.create!(
      locale: "es",
      subject: "Tu carta de Navidad ya se puede abrir",
      preheader: "Lee el recuerdo guardado para hoy.",
      heading: "Llegó tu carta de Navidad",
      body: "Tienes una carta escrita en otra Navidad.",
      cta_text: "Leer tu carta de Navidad",
      active: true
    )

    letter = Letter.new(
      title: "Carta de Navidad",
      email: "reader@example.com",
      content: "Una carta especial guardada con estampilla y fecha especial.",
      deliver_at: 1.year.from_now,
      status: "pending",
      language: "es",
      stamp: stamp,
      special_date: special_date
    )
    letter.save!(validate: false)

    confirm_mail = LetterMailer.stamped_confirmation(letter)
    confirm_html = confirm_mail.html_part.body.decoded
    confirm_text = confirm_mail.text_part.body.decoded
    assert_includes confirm_html, "TIME ECHO"
    assert_includes confirm_html, "POST"
    assert_includes confirm_html, "CAFÉ DE LA MAÑA"
    assert_includes confirm_html, "#8C4A2F"
    assert_includes confirm_html, "Navidad"
    assert_includes confirm_html, "Fecha especial"
    assert_includes confirm_html, 'fill="#6FA384"'
    assert_includes confirm_text, "Fecha especial: Navidad"
    assert_includes confirm_text, "Estampilla: Café de la mañana"

    future_mail = LetterMailer.future_letter(letter)
    future_html = future_mail.html_part.body.decoded
    future_text = future_mail.text_part.body.decoded
    assert_includes future_html, "TIME ECHO"
    assert_includes future_html, "POST"
    assert_includes future_html, "CAFÉ DE LA MAÑA"
    assert_includes future_html, "#8C4A2F"
    assert_includes future_html, "Navidad"
    assert_includes future_html, "Fecha especial"
    assert_includes future_html, 'fill="#6FA384"'
    assert_includes future_text, "Fecha especial: Navidad"
    assert_includes future_text, "Estampilla: Café de la mañana"
  end
end
