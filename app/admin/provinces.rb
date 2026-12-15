ActiveAdmin.register Province do
  permit_params :gst_rate, :pst_rate, :hst_rate
  actions :all, except: %i[new destroy]
  config.sort_order = "name_asc"

  index do
    column :name
    column :abbreviation
    column("GST") { |province| number_to_percentage(province.gst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    column("PST") { |province| number_to_percentage(province.pst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    column("HST") { |province| number_to_percentage(province.hst_rate * 100, precision: 3, strip_insignificant_zeros: true) }
    column("Total tax") do |province|
      total = province.gst_rate + province.pst_rate + province.hst_rate
      number_to_percentage(total * 100, precision: 3, strip_insignificant_zeros: true)
    end
    actions
  end

  filter :name

  form do |f|
    f.semantic_errors
    f.inputs "Tax rates for #{f.object.name}" do
      f.input :gst_rate, hint: "Enter as a decimal: 0.05 = 5%"
      f.input :pst_rate, hint: "Enter as a decimal: 0.07 = 7%"
      f.input :hst_rate, hint: "Enter as a decimal: 0.13 = 13%"
    end
    f.actions
  end
end
