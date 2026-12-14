# frozen_string_literal: true

json.slug question.slug
json.question question.localized_question(locale)
json.questionType question.question_type
json.options question.localized_options(locale)
json.config question.localized_config(locale)
json.position question.position
