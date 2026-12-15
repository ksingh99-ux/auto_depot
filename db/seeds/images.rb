# Attaches an image from db/seed_images to each product (file name = product name)
folder = Rails.root.join("db/seed_images")
count = 0

Product.find_each do |product|
  file = %w[jpg png].map { |ext| folder.join("#{product.name.parameterize}.#{ext}") }.find { |path| File.exist?(path) }
  next unless file

  content_type = file.extname == ".png" ? "image/png" : "image/jpeg"
  product.image.attach(io: File.open(file), filename: file.basename.to_s, content_type: content_type)
  count += 1
end

puts "Attached images to #{count} products."
