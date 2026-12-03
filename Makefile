# Capsa — the channel, and the site that documents it.
#
# The two are separate jobs.  `check` and `lint` are about the channel: they
# resolve the package definitions.  `site` and `site-deploy` are about the
# documentation, and they run in the environment guix.scm pins.
#
#   make check          build and lint every package in the channel
#   make site           build both languages, strictly
#   make site-deploy    publish with mike

.PHONY: check lint site site-deploy clean FORCE

GUILE  = guix shell -q guix guile --
SITE   = UV_PYTHON_DOWNLOADS=never uv run --locked

check:
	$(GUILE) guix build -L. gradus

lint:
	$(GUILE) guix lint -L. gradus

site:
	$(SITE) mkdocs build --strict

# Publish.  mike owns the version directory; the root is rebuilt from the
# version just published so that /en/ and /zh/ are peers.
site-deploy:
	$(SITE) mike deploy --push --update-aliases \
	  $$(sed -n 's/^version = "\(.*\)"/\1/p' pyproject.toml) latest
	# mike writes the version directory; the root is the front door.
	$(SITE) mike set-default --push latest

clean:
	rm -rf site

# Force a rebuild of a target that has no real dependency.
FORCE:
