require "pagy/extras/bootstrap"
require "pagy/extras/overflow"

Pagy::DEFAULT[:limit] = 12
# Asking for a page past the end shows the last page instead of raising.
Pagy::DEFAULT[:overflow] = :last_page
