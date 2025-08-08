defmodule MyAppNameWeb.PageHTML do
  use MyAppNameWeb, :html

  alias MyAppNameWeb.LandingPageComponents

  embed_templates "page_html/*"
end
