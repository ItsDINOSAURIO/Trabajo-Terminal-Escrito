# Trabajo Terminal Escrito

Fuentes de la tesis y anexos digitales del proyecto.

- `main.tex`: documento de la tesis. La sección impresa de apéndice contiene un único QR hacia este repositorio.
- `Digital_Appendix.tex`: contenido original del apéndice, conservado como fuente LaTeX para consulta digital. Es un fragmento que usa el preámbulo de `main.tex` y las rutas de `Figures/`.
- `Code/`: seis archivos de código MATLAB relacionados con la tesis.
- `Figures/`: imágenes, gráficas y archivos de apoyo referenciados por la tesis y el apéndice.
- `Bibliografia.bib`: bibliografía; `logo_ipn.png` y `logo_upiita.png`: logotipos usados por el documento.

Para compilar `main.tex`, use una distribución LaTeX que incluya el paquete `qrcode` y las dependencias declaradas en el preámbulo.