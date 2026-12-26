"""Tạo các PDF mẫu bằng reportlab và pikepdf, độc lập với thư viện PDF mà AIO dùng.

Chạy trong thư mục này: pip install reportlab pikepdf pillow && python make.py
"""

import io
import random

import pikepdf
from PIL import Image, ImageDraw
from reportlab import rl_config
from reportlab.lib.pagesizes import A4
from reportlab.lib.utils import ImageReader
from reportlab.pdfgen import canvas

rl_config.useA85 = 0

# Trang 1 có liên kết tới trang 3, để kiểm tra trang bị bỏ không còn sót trong file.
c = canvas.Canvas("three-pages.pdf", pagesize=A4, invariant=1, pageCompression=0)
for i in (1, 2, 3):
    c.setFont("Helvetica", 48)
    c.drawString(100, 600, f"PAGE-{i}")
    c.bookmarkPage(f"p{i}")
    if i == 1:
        c.linkRect("", "p3", (100, 500, 300, 550), relative=0)
    c.addOutlineEntry(f"Outline {i}", f"p{i}")
    c.showPage()
c.save()

# Kích thước và góc xoay nằm ở nút cha, không nằm ở từng trang.
pdf = pikepdf.open("three-pages.pdf")
for page in pdf.pages:
    for key in ("/MediaBox", "/Rotate"):
        if key in page.obj:
            del page.obj[key]
pdf.Root.Pages.MediaBox = [0, 0, 595, 842]
pdf.Root.Pages.Rotate = 90
pdf.save(
    "inherited.pdf",
    object_stream_mode=pikepdf.ObjectStreamMode.generate,
    deterministic_id=True,
)

pdf = pikepdf.open("three-pages.pdf")
pdf.save("locked.pdf", encryption=pikepdf.Encryption(user="1234", owner="abcd"))
pdf.save(
    "restricted.pdf",
    encryption=pikepdf.Encryption(
        user="", owner="abcd", allow=pikepdf.Permissions(modify_assembly=False)
    ),
)

random.seed(1)
image = Image.new("RGB", (1800, 2400), "white")
draw = ImageDraw.Draw(image)
for _ in range(300):
    x, y = random.randrange(1800), random.randrange(2400)
    color = tuple(random.randrange(256) for _ in range(3))
    draw.ellipse((x, y, x + 60, y + 40), fill=color)
jpeg = io.BytesIO()
image.save(jpeg, "JPEG", quality=92)
with open("photo.jpg", "wb") as file:
    file.write(jpeg.getvalue())
c = canvas.Canvas("scan.pdf", pagesize=A4, invariant=1)
c.drawImage("photo.jpg", 0, 0, 595, 842)
c.showPage()
c.save()
