# Leopold Briefe Images

Repo to generate ARCHE-RDF for Leopold-Briefe Facsimiles

copied from <https://github.com/acdh-oeaw/arche-curationTools/blob/master/tif_lzw.sh>

## image processing

```shell
./src/compress_tiffs.sh
```

adapt path to files you want to lzw-compress and run the script

### JPEG conversion

Convert the `.tif` images directly in the image directory to web-compressed
JPEGs, retaining their dimensions:

```shell
IMG_DIR="/path/to/images" bash ./src/convert_to_jpg.sh
```

The JPEGs are saved in `jpgs/` inside `IMG_DIR`; images whose JPEGs already
exist are skipped. Progress is shown for each image. If `IMG_DIR` is not set,
the path in the script is used. The conversion uses quality 85, removes metadata,
and flattens transparency against white. Multi-page TIFFs are not supported.

### Upload to Cloudflare R2

Credentials are read from `secret.env` (git-ignored):

```bash
R2_BUCKET=leopold-briefe
R2_ACCOUNT_ID=
R2_ACCESS_KEY_ID=
R2_SECRET_ACCESS_KEY=
```

```shell
uv run --env-file secret.env src/upload_r2.py
```

## ARCHE metadaten

Arche metadata a derived from filechecker reports and from baserow-data-dumps

### filechecker

create a new filechecker report

```bash
arche/arche__filechecker.sh
```

`arche/` holds static metadata and `arche__ingest_md.sh` script which calls `src/arche.py` responsible for creating `to_ingest/arche.ttl`
