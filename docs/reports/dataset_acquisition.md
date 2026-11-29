# RetailIQ — Dataset Acquisition Record

## Dataset

Brazilian E-Commerce Public Dataset by Olist.

## Source

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Acquisition Method

Kaggle CLI.

## Acquisition Command

```bash
kaggle datasets download \
    -d olistbr/brazilian-ecommerce \
    -p data/raw
```

## Extraction Command

```bash
unzip data/raw/brazilian-ecommerce.zip -d data/raw/
```

## Acquisition Date

To be recorded after successful acquisition.

## Dataset Version

To be recorded where identifiable from the source.

## License

CC BY-NC-SA 4.0, as listed by the source.

## Archive Verification

To be completed after inspecting the downloaded archive.

## CSV Inventory

To be completed using:

`scripts/01_inventory_dataset.py`

## Integrity

SHA-256 hashes are generated for each extracted CSV file.

## Storage

Original files are stored in:

`data/raw/`

The original data is excluded from Git.

## Status

Pending acquisition verification.
