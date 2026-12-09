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
	$(GUILE) guix build -L. gradus sift

lint:
	$(GUILE) guix lint -L. gradus sift

site:
	$(SITE) mkdocs build --strict

# Publish.  mike owns the version directory; the root is rebuilt from the
# version just published so that /en/ and /zh/ are peers there and every page
# comes from the current build.
site-deploy:
	$(SITE) mike deploy --push --update-aliases \
	  $$(sed -n 's/^version = "\(.*\)"/\1/p' pyproject.toml) latest
	git fetch origin gh-pages
	mkdir -p .build
	rm -rf .build/pages-worktree
	git worktree add --force .build/pages-worktree origin/gh-pages
	./scripts/publish-root.sh .build/pages-worktree \
	  $$(sed -n 's|^site_url: ||p' mkdocs.yml) \
	  $$(sed -n 's|^site_name: ||p' mkdocs.yml)
	cd .build/pages-worktree && git add -A && \
	  { git diff --cached --quiet || \
	    git -c user.name=capsa-docs -c user.email=capsa-docs@localhost \
	      commit -m "rebuild the published root"; } && \
	  git push origin HEAD:gh-pages
	git worktree remove --force .build/pages-worktree

clean:
	rm -rf site

# Force a rebuild of a target that has no real dependency.
FORCE:
