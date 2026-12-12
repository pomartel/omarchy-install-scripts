# Pour l’imprimante Maison, le filtre maison-pdf-normalize utilise qpdf pour
# réencoder une copie temporaire du PDF avant l’impression. Un bogue de PDFio
# peut produire des pages blanches quand le PDF combine ASCII85 et Flate.
# Avant de retirer ce contournement, voir configs/lenovo/maison-pdf-normalize.md.
omarchy-pkg-add qpdf
