
test_that("ZarrSparseMatrixSeed objects", {
    for (zarr_version in 3:2) {
        zad_basename <- paste0("example_v", zarr_version, ".zarr")
        zad_zip <- paste0(zad_basename, ".zip")
        zad_zip_path <- system.file(package="anndataR", "extdata", zad_zip)
        exdir <- tempdir()
        unzip(zad_zip_path, exdir=exdir)
        zad_store <- file.path(exdir, zad_basename)

        ## Groups "/X" and "/layers/counts" contain sparse matrices with
        ## the same geometries (50 x 100) and layouts (csr_matrix).

        X <- ZarrSparseMatrixSeed(zad_store, "/X")
        counts <- ZarrSparseMatrixSeed(zad_store, "/layers/counts")

        for (seed in list(X, counts)) {
            expect_true(is(seed, "CSR_ZarrSparseMatrixSeed"))
            expect_identical(dim(seed), c(50L, 100L))
            expect_identical(chunkdim(seed), c(1L, 100L))
            expect_true(is_sparse(seed))
            expect_true(nzcount(seed) == 4317)

            svt0 <- extract_sparse_array(seed, list(NULL, NULL))
            expect_true(is(svt0, "SVT_SparseMatrix"))
            expect_identical(dim(svt0), dim(seed))
            svt <- extract_sparse_array(seed, list(48:50, 99:100))
            expect_true(is(svt, "SVT_SparseMatrix"))
            expect_identical(dim(svt), c(3L, 2L))
            expect_identical(svt, svt0[48:50, 99:100])

            tseed <- t(seed)
            expect_true(is(tseed, "CSC_ZarrSparseMatrixSeed"))
            expect_identical(dim(tseed), c(100L, 50L))
            expect_identical(chunkdim(tseed), c(100L, 1L))
            expect_true(is_sparse(tseed))
            expect_true(nzcount(tseed) == 4317)
            expect_identical(t(tseed), seed)

            tsvt0 <- extract_sparse_array(tseed, list(NULL, NULL))
            expect_true(is(tsvt0, "SVT_SparseMatrix"))
            expect_identical(dim(tsvt0), dim(tseed))
            expect_identical(tsvt0, t(svt0))
            tsvt <- extract_sparse_array(tseed, list(99:100, 48:50))
            expect_true(is(tsvt, "SVT_SparseMatrix"))
            expect_identical(dim(tsvt), c(2L, 3L))
            expect_identical(tsvt, t(svt))
        }

        ## Group "/layers/csc_counts" contains a sparse matrix:

        csc_counts <- ZarrSparseMatrixSeed(zad_store, "/layers/csc_counts")
        expect_true(is(csc_counts, "CSC_ZarrSparseMatrixSeed"))
        expect_identical(dim(csc_counts), c(50L, 100L))
        expect_identical(chunkdim(csc_counts), c(50L, 1L))
        expect_true(is_sparse(csc_counts))
        expect_true(nzcount(csc_counts) == 4317)

        tseed <- t(csc_counts)
        expect_true(is(tseed, "CSR_ZarrSparseMatrixSeed"))
        expect_identical(dim(tseed), c(100L, 50L))
        expect_identical(chunkdim(tseed), c(1L, 50L))
        expect_true(is_sparse(tseed))
        expect_true(nzcount(tseed) == 4317)
        expect_identical(t(tseed), csc_counts)

        ## 'counts' and 'csc_counts' contain the same data:

        index <- list(NULL, NULL)
        svt1 <- extract_sparse_array(counts, index)
        svt2 <- extract_sparse_array(csc_counts, index)
        expect_identical(svt1, svt2)
        index <- list(48:50, 99:100)
        svt1 <- extract_sparse_array(counts, index)
        svt2 <- extract_sparse_array(csc_counts, index)
        expect_identical(svt1, svt2)
    }
})

