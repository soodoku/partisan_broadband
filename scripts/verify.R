lines <- readLines("data/MD5")
paths <- substring(lines, 35)
stopifnot(length(paths) == 33, !anyDuplicated(paths),
          identical(unname(tools::md5sum(paths)), substr(lines, 1, 32)))
