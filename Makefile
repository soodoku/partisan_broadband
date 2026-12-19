export R_LIBS := $(CURDIR)/.lib
.PHONY: all check analysis media verify setup
all: check
setup:
	Rscript --vanilla scripts/setup.R
verify:
	Rscript --vanilla scripts/verify.R
analysis: verify
	Rscript --vanilla scripts/build.R
media: verify
	Rscript --vanilla scripts/media.R
check: analysis media
	Rscript --vanilla tests/check.R
