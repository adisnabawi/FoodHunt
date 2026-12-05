SimpleForm.setup do |config|
  config.wrappers :default, class: "field", hint_class: "field--hint", error_class: "field--error", valid_class: nil do |b|
    b.use :html5
    b.use :placeholder
    b.optional :maxlength
    b.optional :minlength
    b.optional :pattern
    b.optional :min_max
    b.optional :readonly
    b.use :label, class: "field__label"
    b.use :input, class: "input", error_class: "input--error"
    b.use :full_error, wrap_with: { tag: :p, class: "field__error" }
    b.use :hint, wrap_with: { tag: :p, class: "field__hint" }
  end

  config.wrappers :checkbox, class: "field field--checkbox", error_class: "field--error" do |b|
    b.use :html5
    b.use :input, class: "checkbox"
    b.use :label, class: "field__label field__label--inline"
    b.use :full_error, wrap_with: { tag: :p, class: "field__error" }
  end

  config.default_wrapper = :default
  config.wrapper_mappings = { boolean: :checkbox }
  config.boolean_style = :inline
  config.button_class = "btn btn--primary"
  config.error_notification_tag = :div
  config.error_notification_class = "form-errors"
  config.label_text = ->(label, required, _explicit_label) { "#{label} #{required}" }
  config.required_by_default = true
  config.browser_validations = true
  config.input_class = nil
  config.generate_additional_classes_for = []
end
