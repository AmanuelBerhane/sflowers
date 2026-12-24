# Idempotent seed data for Atelier Flora

AdminUser.find_or_create_by!(email: "admin@flower.local") do |admin|
  admin.name = "Store Owner"
  admin.username = "admin"
  admin.password = "FlowerAdmin!2026"
  admin.password_confirmation = "FlowerAdmin!2026"
end

StoreSetting.current

def sample_floral_svg(title, bg_color, accent_color, petal_color)
  <<~SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 600" width="800" height="600">
      <defs>
        <radialGradient id="glow" cx="50%" cy="45%" r="55%">
          <stop offset="0%" stop-color="#{petal_color}" stop-opacity="0.35"/>
          <stop offset="100%" stop-color="#{bg_color}" stop-opacity="0"/>
        </radialGradient>
      </defs>
      <rect width="800" height="600" fill="#{bg_color}"/>
      <rect width="800" height="600" fill="url(#glow)"/>
      <g transform="translate(400,290)">
        <path d="M0,180 Q-10,80 0,-20" stroke="#{accent_color}" stroke-width="6" fill="none" stroke-linecap="round"/>
        <path d="M0,110 Q-55,75 -70,40 Q-20,55 0,95 Z" fill="#{accent_color}" opacity="0.85"/>
        <path d="M0,85 Q60,50 75,15 Q20,30 0,70 Z" fill="#{accent_color}" opacity="0.75"/>
        <g transform="translate(0,-35)">
          <ellipse cx="0" cy="-42" rx="28" ry="48" fill="#{petal_color}" opacity="0.9"/>
          <ellipse cx="40" cy="-12" rx="28" ry="48" transform="rotate(72 40 -12)" fill="#{petal_color}" opacity="0.85"/>
          <ellipse cx="25" cy="34" rx="28" ry="48" transform="rotate(144 25 34)" fill="#{petal_color}" opacity="0.8"/>
          <ellipse cx="-25" cy="34" rx="28" ry="48" transform="rotate(216 -25 34)" fill="#{petal_color}" opacity="0.85"/>
          <ellipse cx="-40" cy="-12" rx="28" ry="48" transform="rotate(288 -40 -12)" fill="#{petal_color}" opacity="0.9"/>
          <circle cx="0" cy="0" r="22" fill="#F4C95D"/>
          <circle cx="0" cy="0" r="12" fill="#D99B26"/>
        </g>
      </g>
      <text x="400" y="545" font-family="Georgia, serif" font-size="22" fill="#{accent_color}" text-anchor="middle" opacity="0.75">#{ERB::Util.html_escape(title)}</text>
    </svg>
  SVG
end

portfolio_samples = [
  {
    title: "Velvet Rose & Peony Hand-Tie",
    category: "Bouquets",
    description: "Garden roses, blush peonies, and silver-dollar eucalyptus wrapped in organic linen.",
    price: 75.00,
    featured: true,
    position: 1,
    colors: ["#F6EFE8", "#1F3A2E", "#D67B7B"]
  },
  {
    title: "Ivory Bridal Cascade",
    category: "Weddings",
    description: "Phalaenopsis orchids, ranunculus, and trailing jasmine crafted for timeless ceremonies.",
    price: 185.00,
    featured: true,
    position: 2,
    colors: ["#F2F4EF", "#2C4A3E", "#F7F3EA"]
  },
  {
    title: "Golden Hour Table Centerpiece",
    category: "Events",
    description: "Warm terracotta dahlias, chamomile, and driedruscus in a handcrafted ceramic vessel.",
    price: 120.00,
    featured: false,
    position: 3,
    colors: ["#F8EFE6", "#3E4A35", "#D9825B"]
  },
  {
    title: "Spring Meadow Basket",
    category: "Seasonal",
    description: "Fresh tulips, sweet peas, and daffodils arranged in a woven willow basket.",
    price: 68.00,
    featured: false,
    position: 4,
    colors: ["#EEF3EC", "#1F3A2E", "#E8B84B"]
  }
]

portfolio_samples.each do |attrs|
  colors = attrs.delete(:colors)
  item = PortfolioItem.find_or_create_by!(title: attrs[:title]) do |p|
    p.assign_attributes(attrs)
  end
  unless item.image.attached?
    svg = sample_floral_svg(item.title, *colors)
    item.image.attach(
      io: StringIO.new(svg),
      filename: "#{item.title.parameterize}.svg",
      content_type: "image/svg+xml"
    )
  end
end

package_samples = [
  {
    name: "Petite Morning Bouquet",
    description: "A cheerful daily arrangement perfect for birthdays, thank-yous, or brightening a desk.",
    price: 45.00,
    items_included: "9 seasonal stems\nEucalyptus greenery\nHandwritten note card\nKraft & ribbon wrap",
    active: true,
    featured: false,
    colors: ["#F5EFE9", "#1F3A2E", "#E09182"]
  },
  {
    name: "Signature Romance Collection",
    description: "Our most-loved luxury bouquet paired with a glass vase and artisan chocolates.",
    price: 95.00,
    items_included: "18 long-stem garden roses & peonies\nClear fluted glass vase\nArtisan dark chocolate box\nComplimentary gift card",
    active: true,
    featured: true,
    colors: ["#F7ECEA", "#1F3A2E", "#C85A66"]
  },
  {
    name: "Grand Celebration Suite",
    description: "Statement floral centerpiece and matching bouquet designed for anniversaries and milestones.",
    price: 165.00,
    items_included: "24+ premium seasonal blooms & orchids\nCeramic statement vase\nMatching petite table arrangement\nPriority same-day care",
    active: true,
    featured: false,
    colors: ["#EFF2EE", "#1F3A2E", "#D49B4B"]
  }
]

package_samples.each do |attrs|
  colors = attrs.delete(:colors)
  pkg = Package.find_or_create_by!(name: attrs[:name]) do |p|
    p.assign_attributes(attrs)
  end
  unless pkg.image.attached?
    svg = sample_floral_svg(pkg.name, *colors)
    pkg.image.attach(
      io: StringIO.new(svg),
      filename: "#{pkg.name.parameterize}.svg",
      content_type: "image/svg+xml"
    )
  end
end

puts "Seeded #{AdminUser.count} admin(s), #{PortfolioItem.count} portfolio items, #{Package.count} packages."
