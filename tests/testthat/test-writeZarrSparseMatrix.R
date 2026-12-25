
.test_fill_csr_ZarrSparseMatrixRealizationSink_with_zeros <-
    function(sparse.layout, zarr_version)
{
    sink <- ZarrSparseMatrixRealizationSink(c(15, 20),
                                            sparse.layout=sparse.layout,
                                            zarr_version=zarr_version)
    expect_true(is(sink, "ZarrSparseMatrixRealizationSink"))
    expect_identical(dim(sink), c(15L, 20L))
    expect_identical(chunkdim(sink), c(1L, 20L))
    expect_identical(type(sink), "double")

    ## Invalid viewport: does not span full rows!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 1), c(10, 19)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: does not span full rows!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 2), c(10, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: does not start at beginning of sink!
    viewport <- ArrayViewport(dim(sink), IRanges(c(2, 1), c(10, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Valid viewport.
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 1), c(10, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    sink <- write_block(sink, viewport, block)

    ## Invalid viewport: not adjacent to previously written block!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 1), c(5, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: not adjacent to previously written block!
    viewport <- ArrayViewport(dim(sink), IRanges(c(10, 1), c(14, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: not adjacent to previously written block!
    viewport <- ArrayViewport(dim(sink), IRanges(c(12, 1), c(14, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Valid viewport.
    viewport <- ArrayViewport(dim(sink), IRanges(c(11, 1), c(14, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    sink <- write_block(sink, viewport, block)

    ## Trying to close too soon.
    expect_error(close(sink), regexp="cannot close")

    ## Valid viewport.
    viewport <- ArrayViewport(dim(sink), IRanges(c(15, 1), c(15, 20)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    sink <- write_block(sink, viewport, block)

    close(sink)

    seed <- as(sink, "ZarrSparseMatrixSeed")
    expect_true(is(seed, "ZarrSparseMatrixSeed"))
    expect_identical(dim(seed), dim(sink))
    expect_identical(chunkdim(seed), chunkdim(sink))
    expect_identical(type(seed), type(sink))

    data <- ZarrArray:::.read_zarr_sparse_data(path(seed), group(seed), NULL)
    expect_identical(data, numeric(0))

    indices <- ZarrArray:::.read_zarr_sparse_indices(path(seed), group(seed))
    expect_identical(indices, integer(0))

    indptr <- ZarrArray:::.read_zarr_sparse_indptr(path(seed), group(seed))
    expect_identical(indptr, numeric(1 + nrow(seed)))
}

.test_fill_csc_ZarrSparseMatrixRealizationSink_with_zeros <-
    function(zarr_version)
{
    sink <- ZarrSparseMatrixRealizationSink(c(20, 15),
                                            sparse.layout="csc",
                                            zarr_version=zarr_version)
    expect_true(is(sink, "ZarrSparseMatrixRealizationSink"))
    expect_identical(dim(sink), c(20L, 15L))
    expect_identical(chunkdim(sink), c(20L, 1L))
    expect_identical(type(sink), "double")

    ## Invalid viewport: does not span full columns!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 1), c(19, 10)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: does not span full columns!
    viewport <- ArrayViewport(dim(sink), IRanges(c(2, 1), c(20, 10)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: does not start at beginning of sink!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 2), c(20, 10)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Valid viewport.
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 1), c(20, 10)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    sink <- write_block(sink, viewport, block)

    ## Invalid viewport: not adjacent to previously written block!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 1), c(20, 5)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: not adjacent to previously written block!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 10), c(20, 14)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Invalid viewport: not adjacent to previously written block!
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 12), c(20, 14)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    expect_error(write_block(sink, viewport, block),
                 regexp="Invalid viewport", ignore.case=TRUE)

    ## Valid viewport.
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 11), c(20, 14)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    sink <- write_block(sink, viewport, block)

    ## Trying to close too soon.
    expect_error(close(sink), regexp="cannot close")

    ## Valid viewport.
    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 15), c(20, 15)))
    block <- matrix(0, nrow=nrow(viewport), ncol=ncol(viewport))
    sink <- write_block(sink, viewport, block)

    close(sink)

    seed <- as(sink, "ZarrSparseMatrixSeed")
    expect_true(is(seed, "ZarrSparseMatrixSeed"))
    expect_identical(dim(seed), dim(sink))
    expect_identical(chunkdim(seed), chunkdim(sink))
    expect_identical(type(seed), type(sink))

    data <- ZarrArray:::.read_zarr_sparse_data(path(seed), group(seed), NULL)
    expect_identical(data, numeric(0))

    indices <- ZarrArray:::.read_zarr_sparse_indices(path(seed), group(seed))
    expect_identical(indices, integer(0))

    indptr <- ZarrArray:::.read_zarr_sparse_indptr(path(seed), group(seed))
    expect_identical(indptr, numeric(1 + ncol(seed)))
}

test_that("fill ZarrSparseMatrixRealizationSink with zeros", {

    expect_true(extends("ZarrSparseMatrixRealizationSink", "RealizationSink"))

    for (zarr_version in 3:2) {
        for (sparse.layout in c("tenx", "csr")) {
            .test_fill_csr_ZarrSparseMatrixRealizationSink_with_zeros(
                                                  sparse.layout=sparse.layout,
                                                  zarr_version=zarr_version)
        }
        .test_fill_csc_ZarrSparseMatrixRealizationSink_with_zeros(zarr_version)
    }
})

test_that("fill ZarrSparseMatrixRealizationSink with sparse matrix", {

    sink <- ZarrSparseMatrixRealizationSink(c(15, 9), type="integer")
    expect_true(is(sink, "ZarrSparseMatrixRealizationSink"))
    expect_identical(dim(sink), c(15L, 9L))
    expect_identical(chunkdim(sink), c(1L, 9L))
    expect_identical(type(sink), "integer")

    set.seed(2009)
    svt <- poissonSparseMatrix(nrow(sink), ncol(sink), density=0.3)

    viewport <- ArrayViewport(dim(sink), IRanges(c(1, 1), c(2, 9)))
    sink <- write_block(sink, viewport, svt[1:2, ])
    viewport <- ArrayViewport(dim(sink), IRanges(c(3, 1), c(5, 9)))
    sink <- write_block(sink, viewport, as.matrix(svt[3:5, ]))
    viewport <- ArrayViewport(dim(sink), IRanges(c(6, 1), c(6, 9)))
    sink <- write_block(sink, viewport, svt[6, , drop=FALSE])
    viewport <- ArrayViewport(dim(sink), IRanges(c(7, 1), c(10, 9)))
    sink <- write_block(sink, viewport, as(svt[7:10, ], "dgCMatrix"))

    ## Trying to close too soon.
    expect_error(close(sink), regexp="cannot close")

    viewport <- ArrayViewport(dim(sink), IRanges(c(11, 1), c(15, 9)))
    sink <- write_block(sink, viewport, as(svt[11:15, ], "COO_SparseMatrix"))

    close(sink)

    seed <- as(sink, "ZarrSparseMatrixSeed")
    expect_true(is(seed, "ZarrSparseMatrixSeed"))
    expect_identical(dim(seed), dim(sink))
    expect_identical(chunkdim(seed), chunkdim(sink))
    expect_identical(type(seed), type(sink))

    tsvt <- t(svt)  # because 'seed' uses CSR layout
    expected_data <- nzvals(tsvt)
    Mindex <- nzwhich(tsvt, arr.ind=TRUE)

    data <- ZarrArray:::.read_zarr_sparse_data(path(seed), group(seed), NULL)
    expect_identical(data, expected_data)

    indices <- ZarrArray:::.read_zarr_sparse_indices(path(seed), group(seed))
    expect_identical(indices, Mindex[ , 1L] - 1L)

    indptr <- ZarrArray:::.read_zarr_sparse_indptr(path(seed), group(seed))
    expect_identical(rep.int(seq_len(nrow(seed)), diff(indptr)), Mindex[ , 2L])
})

test_that("0-row or 0-col ZarrSparseMatrixRealizationSink", {
    ## ZarrSparseMatrixRealizationSink() will pass its 'type' argument to
    ## the 'data_type' argument of Rarr::create_empty_zarr_array(), which
    ## doesn't accept "complex" or "raw" at the moment.
    ## Also we don't support 'type="character"' at the moment (see TODOs
    ## in R/writeZarrSparseMatrix.R).
    ## TODO: Add "character" to list of types below once it's supported.
    for (type in c("integer", "logical", "double")) {

        ## 0-row sink:

        sink <- ZarrSparseMatrixRealizationSink(c(0, 20), type=type)
        expect_true(is(sink, "ZarrSparseMatrixRealizationSink"))
        expect_identical(dim(sink), c(0L, 20L))
        expect_identical(chunkdim(sink), c(0L, 20L))
        expect_identical(type(sink), type)

        seed <- as(sink, "ZarrSparseMatrixSeed")
        expect_true(is(seed, "ZarrSparseMatrixSeed"))
        expect_identical(dim(seed), dim(sink))
        expect_identical(chunkdim(seed), chunkdim(sink))
        expect_identical(type(seed), type(sink))

        ## 0-col sink:

        sink <- ZarrSparseMatrixRealizationSink(c(15, 0), type=type)
        expect_true(is(sink, "ZarrSparseMatrixRealizationSink"))
        expect_identical(dim(sink), c(15L, 0L))
        expect_identical(chunkdim(sink), c(1L, 0L))
        expect_identical(type(sink), type)

        expect_error(as(sink, "ZarrSparseMatrixSeed"),  # too soon!
                     regexp="cannot close")

        viewport <- ArrayViewport(dim(sink), IRanges(start=c(1, 1),
                                                     end  =c(11, ncol(sink))))
        block <- matrix(vector(type), nrow=nrow(viewport), ncol=ncol(viewport))
        sink <- write_block(sink, viewport, block)

        expect_error(as(sink, "ZarrSparseMatrixSeed"),  # still too soon!
                     regexp="cannot close")

        ## Invalid viewport: not adjacent to previously written block!
        viewport <- ArrayViewport(dim(sink), IRanges(start=c(13, 1),
                                                     end  =c(15, ncol(sink))))
        block <- matrix(vector(type), nrow=nrow(viewport), ncol=ncol(viewport))
        expect_error(write_block(sink, viewport, block),
                     regexp="Invalid viewport", ignore.case=TRUE)

        viewport <- ArrayViewport(dim(sink), IRanges(start=c(12, 1),
                                                     end  =c(15, ncol(sink))))
        block <- matrix(vector(type), nrow=nrow(viewport), ncol=ncol(viewport))
        sink <- write_block(sink, viewport, block)

        seed <- as(sink, "ZarrSparseMatrixSeed")
        expect_true(is(seed, "ZarrSparseMatrixSeed"))
        expect_identical(dim(seed), dim(sink))
        expect_identical(chunkdim(seed), chunkdim(sink))
        expect_identical(type(seed), type(sink))
    }
})

test_that("writeZarrSparseMatrix", {
    set.seed(2009)
    svt <- poissonSparseMatrix(100, 375, density=0.4) * c(0.1, -0.1)
    m <- as.matrix(svt)
    dgr <- as(m, "dgRMatrix")

    library(HDF5Array)
    TENx <- writeTENxMatrix(svt)

    objects <- list(svt, m, dgr, TENx)

    ## By default, blocks are much bigger than 'svt', so, BLOCK_write_to_sink(),
    ## the workhorse behind writeZarrSparseMatrix(), would walk on a grid
    ## made of a single block that covers the full matrix-like object to
    ## write.
    ## So choosing a block size that will induce a grid made of 3 blocks.
    ## This can be seen by calling writeZarrSparseMatrix() with 'verbose=TRUE'.
    setAutoBlockSize(135000)

    for (zarr_version in 3:2) {
        zarr_store <- tempfile(fileext=".zarr")
        for (i in seq_along(objects)) {
            x <- objects[[i]]
            group <- paste0("/M", i)
            ZSM <- writeZarrSparseMatrix(x, zarr_store=zarr_store, group=group,
                                         zarr_version=zarr_version)
            expect_true(is(ZSM, "ZarrSparseMatrix"))
            expect_identical(dim(ZSM), dim(svt))
            expect_identical(chunkdim(ZSM), c(1L, 375L))
            expect_identical(path(ZSM), zarr_store)
            expect_identical(group(ZSM), group)
            expect_identical(extract_sparse_array(ZSM, list(NULL, NULL)), svt)
            expect_identical(as.matrix(ZSM), m)
        }
    }
})

