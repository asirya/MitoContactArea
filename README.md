# MitoContactArea
Contact5All is an ImageJ macro for quantifying contacts between mitochondrial and lipid droplets in 3D images. It is designed to handle super-resolution z-stack images while remaining robust to uneven background and ImageJ memory limitations.

## Requirements
- ImageJ
- Two separate z-stack images (TIFF format), one per fluorescence channel

## Files
**Contact5All_v5_All.ijm**

Version for single-image analysis and parameter tuning.

**Contact5All_v5_Batch.ijm**

Batch-processing version for analyzing multiple image pairs in a given folder.

## How to Use (Contact5All_v5_All)
1. Load a two z-stack images
2. Run Contact5All_v5_All.ijm. A GUI will show up:
<img width="405" height="440" alt="image" src="https://github.com/user-attachments/assets/4c54c843-fe7f-4cc7-b6f0-102c22c09a2f" />

3. Set preprocessing parameters:
    - Gaussian blur radius
    - Background subtraction radius
    - Thresholding method (Options: Otsu, Default, Huang, Intermodes, IsoData, Li, MaxEntropy, Mean, MinError, Minimum, Moments, Percentile, RenyiEntropy, Shanbhag, Triangle, Yen)
    - Lower intensity cutoff
4. Run the analysis
5. Export results from the results table, save contact images if needed. 

## Output
- Contact region displayed on image (as white lines)
- Image mask for both channels
- Total contact volume
- Total mask volume for both channel
