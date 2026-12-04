# Trabajo Terminal Escrito

Fuentes de la tesis y apéndice digital del proyecto.

- main.tex: documento principal; el apéndice impreso dirige al apéndice digital mediante un único código QR al repositorio.
- Apéndice/Digital_Appendix.tex: fuente LaTeX del contenido del apéndice digital.
- Apéndice/Codigo/: seis programas MATLAB, agrupados por función.
- Apéndice/Graficas_permitividad/: comparaciones de permitividad de phantoms y tejido ex vivo.
- Apéndice/Validacion_volumetrica/: imágenes usadas para validar el cálculo volumétrico.
- Apéndice/Histogramas_reconstruccion/: histogramas agrupados en Imagen_01 a Imagen_30.
- Figures/: imágenes usadas por el cuerpo de la tesis.
- Bibliografia.bib, logo_ipn.png y logo_upiita.png: bibliografía y logotipos del documento.

Los archivos generados al compilar se guardan en LaTex_build/ y están excluidos de Git. Para compilar main.tex, use una distribución LaTeX que incluya qrcode y las dependencias declaradas en el preámbulo.
