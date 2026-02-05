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
2. Run Contact5All_v5_All.ijm
3. Set preprocessing parameters in the GUI:
    - Gaussian blur radius
    - Background subtraction radius
    - Thresholding method
    - Lower intensity cutoff
4. Run the analysis
5. Export results from the results table, save contact images if needed. 

## Output
- Contact region displayed on image (as white lines)
- Image mask for both channels
- Total contact volume
- Total mask volume for both channel
