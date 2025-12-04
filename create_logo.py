from PIL import Image, ImageDraw, ImageFont
import os

# Create a 1024x1024 image with indigo background
img = Image.new('RGB', (1024, 1024), color='#6366F1')
d = ImageDraw.Draw(img)

try:
    # Try to use Arial Bold font
    font = ImageFont.truetype('arialbd.ttf', 650)
except:
    try:
        # Try Arial regular
        font = ImageFont.truetype('arial.ttf', 650)
    except:
        try:
            # Try system font on Windows
            font = ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf', 650)
        except:
            # Fallback to a reasonable size default font
            font = ImageFont.load_default()

# Draw white "M" in the center
d.text((512, 512), 'M', fill='white', font=font, anchor='mm')

# Make sure the directory exists
os.makedirs('assets/images', exist_ok=True)

# Save the logo
img.save('assets/images/momenta_logo.png')
print('✓ Momenta logo created successfully at: assets/images/momenta_logo.png')
