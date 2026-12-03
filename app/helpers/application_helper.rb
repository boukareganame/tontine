module ApplicationHelper
  STATUS_COLORS = {
    "pending" => "bg-amber-100 text-amber-800",
    "active" => "bg-green-100 text-green-800",
    "completed" => "bg-blue-100 text-blue-800",
    "cancelled" => "bg-gray-200 text-gray-700",
    "confirmed" => "bg-green-100 text-green-800",
    "rejected" => "bg-red-100 text-red-800",
    "scheduled" => "bg-blue-100 text-blue-800",
    "distributed" => "bg-green-100 text-green-800",
    "initiated" => "bg-gray-100 text-gray-700",
    "processing" => "bg-amber-100 text-amber-800",
    "failed" => "bg-red-100 text-red-800",
    "accepted" => "bg-green-100 text-green-800",
    "declined" => "bg-red-100 text-red-800",
    "expired" => "bg-gray-200 text-gray-700"
  }.freeze

  def page_title(title)
    content_for(:title, title)
    title
  end

  def status_color(status)
    STATUS_COLORS.fetch(status.to_s, "bg-gray-100 text-gray-700")
  end

  # Libellé français d'une valeur d'enum (clés dans config/locales/fr.yml, section enums)
  def enum_label(record, attribute)
    value = record.public_send(attribute)
    t("enums.#{record.model_name.i18n_key}.#{attribute}.#{value}", default: value.to_s.humanize)
  end

  def status_badge(record, attribute = :status)
    tag.span(enum_label(record, attribute), class: "badge #{status_color(record.public_send(attribute))}")
  end

  def frequency_label(frequency)
    t("enums.tontine.frequency.#{frequency}", default: frequency.to_s)
  end

  def payment_method_label(method)
    t("enums.payment.payment_method.#{method}", default: method.to_s.humanize)
  end

  def money(amount)
    number_to_currency(amount, unit: "FCFA", format: "%n %u", precision: 0, delimiter: " ", separator: ",")
  end

  def avatar(user, size: "h-9 w-9 text-sm")
    tag.span(user.initials, class: "inline-flex #{size} shrink-0 items-center justify-center rounded-full bg-indigo-100 font-semibold text-indigo-700")
  end

  def flash_classes(type)
    case type.to_s
    when "notice" then "border-green-200 bg-green-50 text-green-800"
    when "alert" then "border-red-200 bg-red-50 text-red-800"
    else "border-gray-200 bg-gray-50 text-gray-800"
    end
  end

  def nav_link_class(path)
    base = "rounded-md px-3 py-2 text-sm font-medium"
    if current_page?(path)
      "#{base} bg-indigo-50 text-indigo-700"
    else
      "#{base} text-gray-600 hover:bg-gray-100 hover:text-gray-900"
    end
  end

  def form_errors(record)
    return if record.errors.empty?

    tag.div(class: "mb-4 rounded-md border border-red-200 bg-red-50 p-4 text-sm text-red-800") do
      safe_join([
        tag.p("Veuillez corriger les erreurs suivantes :", class: "font-medium"),
        tag.ul(safe_join(record.errors.full_messages.map { |message| tag.li(message) }), class: "mt-2 list-disc pl-5")
      ])
    end
  end
end
