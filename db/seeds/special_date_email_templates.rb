# frozen_string_literal: true

templates_by_slug = {
  "christmas" => {
    "en" => {
      subject: "Your Christmas letter is ready to open",
      preheader: "Pour something warm and read the holiday note sealed for today.",
      heading: "A Christmas letter arrived for you",
      body: "Before the day fills up with noise and wrapping paper, take five quiet minutes for this.\n\nYou have a letter waiting from an earlier Christmas, sealed with the people and small traditions you wanted to remember today.",
      cta_text: "Read your Christmas letter"
    },
    "es" => {
      subject: "Tu carta de Navidad ya se puede abrir",
      preheader: "Sírvete algo caliente y lee el recuerdo navideño guardado para hoy.",
      heading: "Llegó tu carta de Navidad",
      body: "Antes de que el día se llene de ruido y celebraciones, regálate cinco minutos en calma.\n\nTienes una carta escrita en otra Navidad, guardada con las personas y las pequeñas tradiciones que querías recordar hoy.",
      cta_text: "Leer tu carta de Navidad"
    }
  },
  "new-years-day" => {
    "en" => {
      subject: "Your New Year's Day letter has arrived",
      preheader: "Look back at the promises and plans set on a previous January 1st.",
      heading: "A letter for the first day of the year",
      body: "A brand-new calendar sits in front of you, and a letter from a previous New Year's Day just landed in your inbox.\n\nOpen it before the year picks up speed to see which goals stayed true and what surprised you along the way.",
      cta_text: "Read your New Year letter"
    },
    "es" => {
      subject: "Llegó tu carta de Año Nuevo",
      preheader: "Vuelve a leer las metas y promesas escritas en un 1 de enero anterior.",
      heading: "Una carta para el primer día del año",
      body: "Tienes un calendario nuevo por delante y una carta de un Año Nuevo anterior acaba de llegar a tu correo.\n\nÁbrela antes de que el año tome velocidad para descubrir qué propósitos siguen contigo y qué te sorprendió en el camino.",
      cta_text: "Leer tu carta de Año Nuevo"
    }
  },
  "valentines-day" => {
    "en" => {
      subject: "A Valentine's Day letter is waiting for you",
      preheader: "Read the words about love and closeness kept specifically for February 14.",
      heading: "Words kept for Valentine's Day",
      body: "Someone took time to write down what love and connection felt like on an earlier Valentine's Day, then saved it until today.\n\nOpen it now and spend a quiet minute with the affection preserved inside.",
      cta_text: "Read your Valentine's letter"
    },
    "es" => {
      subject: "Tienes una carta de San Valentín esperándote",
      preheader: "Lee las palabras de cariño y cercanía guardadas especialmente para hoy.",
      heading: "Palabras guardadas para San Valentín",
      body: "Esta carta fue escrita para guardar lo que significaban el amor y la compañía en un San Valentín anterior, pensada para hoy.\n\nÁbrela ahora y dedica un minuto tranquilo al afecto que espera adentro.",
      cta_text: "Leer tu carta de San Valentín"
    }
  },
  "international-womens-day" => {
    "en" => {
      subject: "Your International Women's Day letter arrived",
      preheader: "Revisit the stories, strength, and gratitude sealed for March 8.",
      heading: "A letter kept for International Women's Day",
      body: "This letter was sealed on March 8 to honor courage, hard-won progress, and the women who leave a lasting mark on our lives.\n\nOpen it today to read the gratitude and reflections saved for this date.",
      cta_text: "Read your March 8 letter"
    },
    "es" => {
      subject: "Llegó tu carta del Día Internacional de la Mujer",
      preheader: "Reencuéntrate con la admiración, las historias y la gratitud selladas para el 8 de marzo.",
      heading: "Una carta guardada para el 8 de marzo",
      body: "Esta carta se selló para reconocer la valentía, el camino recorrido y a las mujeres que dejan una huella profunda en nuestra vida.\n\nÁbrela hoy para leer la gratitud y las reflexiones reservadas para esta fecha.",
      cta_text: "Leer tu carta del 8 de marzo"
    }
  },
  "mothers-day" => {
    "en" => {
      subject: "A Mother's Day letter is ready to read",
      preheader: "Open the memories, lessons, and gratitude sealed for Mother's Day.",
      heading: "A letter kept for Mother's Day",
      body: "The everyday advice, shared meals, and quiet care that shape a family can blur together as years pass.\n\nA letter sealed for Mother's Day is now unlocked so you can revisit those memories while today is still fresh.",
      cta_text: "Read your Mother's Day letter"
    },
    "es" => {
      subject: "Tu carta del Día de la Madre está lista",
      preheader: "Abre los recuerdos, enseñanzas y agradecimientos guardados para hoy.",
      heading: "Una carta guardada para el Día de la Madre",
      body: "Los consejos cotidianos, las sobremesas y el cuidado silencioso pueden difuminarse cuando pasan los años.\n\nTu carta del Día de la Madre ya está desbloqueada para que vuelvas a esos recuerdos hoy mismo.",
      cta_text: "Leer tu carta del Día de la Madre"
    }
  },
  "graduation-season" => {
    "en" => {
      subject: "You made it. Open your graduation letter.",
      preheader: "Every late night paid off. Read the graduation note waiting for you today.",
      heading: "A graduation letter worth celebrating",
      body: "You put in the work, crossed the finish line, and earned this moment.\n\nBefore the next big step pulls you forward, open the graduation letter saved for today and take in how far you have come.",
      cta_text: "Open your graduation letter"
    },
    "es" => {
      subject: "Lo lograste. Abre tu carta de graduación.",
      preheader: "Todo el esfuerzo valió la pena. Lee el mensaje de graduación guardado para hoy.",
      heading: "Una carta para celebrar tu graduación",
      body: "Te esforzaste, cruzaste la meta y te ganaste este momento.\n\nAntes de que empiece tu próximo gran paso, abre la carta de graduación guardada para hoy y disfruta todo lo que has construido.",
      cta_text: "Abrir tu carta de graduación"
    }
  },
  "fathers-day" => {
    "en" => {
      subject: "A Father's Day letter is waiting for you",
      preheader: "Open the stories, advice, and appreciation saved for Father's Day.",
      heading: "A letter kept for Father's Day",
      body: "Some of the best lessons come from steady presence, shared stories, and phrases you still quote years later.\n\nYour Father's Day letter has arrived. Open it today to read the memories and thanks saved for you.",
      cta_text: "Read your Father's Day letter"
    },
    "es" => {
      subject: "Tienes una carta del Día del Padre lista",
      preheader: "Abre las historias, frases y palabras de aprecio guardadas para hoy.",
      heading: "Una carta guardada para el Día del Padre",
      body: "Algunas de las mejores lecciones llegan con una compañía firme, historias compartidas y frases que seguimos recordando años después.\n\nTu carta del Día del Padre acaba de llegar. Ábrela hoy para leer el agradecimiento guardado para ti.",
      cta_text: "Leer tu carta del Día del Padre"
    }
  },
  "anniversary" => {
    "en" => {
      subject: "Your Anniversary letter is ready to unseal",
      preheader: "Celebrate another year by reading the memories sealed for this exact date.",
      heading: "A letter saved for your Anniversary",
      body: "Another year of shared stories, small rituals, and ordinary days has brought you back to this date.\n\nYour Anniversary letter is ready to open. Take a moment to read what this chapter meant when the seal was pressed.",
      cta_text: "Read your Anniversary letter"
    },
    "es" => {
      subject: "Tu carta de Aniversario está lista para abrir",
      preheader: "Celebra un año más leyendo los recuerdos sellados especialmente para esta fecha.",
      heading: "Una carta guardada para tu Aniversario",
      body: "Un año más de historias compartidas, pequeños rituales y días cotidianos te trae de vuelta a esta fecha.\n\nTu carta de Aniversario ya se puede abrir. Tómate un momento para recordar lo que significaba este capítulo cuando la sellaste.",
      cta_text: "Leer tu carta de Aniversario"
    }
  },
  "birthday" => {
    "en" => {
      subject: "Happy Birthday, your time-capsule letter arrived",
      preheader: "A birthday letter sealed from an earlier year is waiting for you today.",
      heading: "A Birthday letter arrived for you",
      body: "Happy Birthday. Before the messages and celebrations sweep your day away, a letter saved for this exact birthday just landed.\n\nOpen it now to read the wishes, perspective, and memories set aside for your new year ahead.",
      cta_text: "Read your Birthday letter"
    },
    "es" => {
      subject: "Feliz Cumpleaños, llegó tu carta del tiempo",
      preheader: "Una carta de cumpleaños sellada en otro año te está esperando hoy.",
      heading: "Llegó tu carta de Cumpleaños",
      body: "Feliz Cumpleaños. Antes de que los saludos y la celebración se lleven el día, acaba de llegar una carta guardada para esta fecha.\n\nÁbrela hoy para leer los deseos, recuerdos y perspectiva preparados para este nuevo año.",
      cta_text: "Leer tu carta de Cumpleaños"
    }
  }
}

seeded_count = 0

templates_by_slug.each do |slug, locales_map|
  special_date = SpecialDate.find_by(slug: slug)
  unless special_date
    puts "Skipping email templates for unknown SpecialDate slug='#{slug}'"
    next
  end

  locales_map.each do |locale, attrs|
    template = special_date.email_templates.find_or_initialize_by(locale: locale)
    template.update!(
      subject: attrs[:subject],
      preheader: attrs[:preheader],
      heading: attrs[:heading],
      body: attrs[:body],
      cta_text: attrs[:cta_text],
      active: true
    )
    seeded_count += 1
  end
end

puts "Seeded #{seeded_count} Special Date email templates across #{SpecialDateEmailTemplate.distinct.count(:special_date_id)} Special Dates."
