## Data Source

RetailIQ uses the Brazilian E-Commerce Public Dataset by Olist.

- Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
- Geography: Brazil
- Period: 2016–2018
- License: CC BY-NC-SA 4.0

The dataset is used for non-commercial educational and portfolio analysis.

The dataset is not Kenyan and findings from it will not be presented as evidence of Kenyan retail behaviour.

Original source files are excluded from Git.

See:

- `docs/data_source.md`
- `docs/reports/dataset_acquisition.md`
- `docs/reports/dataset_inventory.json`

## Data Acquisition

The dataset is downloaded using the Kaggle CLI.

See the Batch 1 acquisition documentation for the acquisition procedure.

The source inventory is generated using:

```bash
python scripts/01_inventory_dataset.py
```

The inventory records file sizes, SHA-256 hashes, CSV record counts and column names.
