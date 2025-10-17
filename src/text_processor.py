import logging
import os
import re
import tempfile
from io import BytesIO
from typing import List, Tuple

import cv2
import fitz  # PyMuPDF
import numpy as np
import pandas as pd
import pdfplumber
import pytesseract
import unicodedata
from PIL import Image
from docling_core.types.doc.page import TextCellUnit
from docling_parse.pdf_parser import DoclingPdfParser

# Initialize parser and logger
parser = DoclingPdfParser()
logger = logging.getLogger(__name__)

def clean_text(
    text: str,
    normalize_unicode: bool = True,
    remove_extra_whitespace: bool = True,
    preserve_structure: bool = True,
    remove_control_chars: bool = True,
    fix_encoding_issues: bool = True,
) -> str:
    """
    Clean text while PRESERVING all languages and characters
    """
    if not text:
        return ""

    # Fix common encoding issues
    if fix_encoding_issues:
        replacements = {
            "â€™": "'",
            "â€œ": '"',
            "â€": '"',
            'â€"': "–",
            'â€"': "—",
            "Ã©": "é",
            "Ã¨": "è",
            "Ã ": "à",
            "Ã¢": "â",
            "Ã§": "ç",
            "Ã±": "ñ",
            "Ã¼": "ü",
            "Ã¶": "ö",
            "Ã¤": "ä",
            "â‚¬": "€",
        }
        for bad, good in replacements.items():
            text = text.replace(bad, good)

    # Normalize unicode
    if normalize_unicode:
        text = unicodedata.normalize("NFC", text)

    # Remove control characters but keep all visible characters
    if remove_control_chars:
        cleaned_chars = []
        for char in text:
            cat = unicodedata.category(char)
            if cat[0] not in ["C"] or char in "\n\r\t":
                cleaned_chars.append(char)
            else:
                cleaned_chars.append(" ")
        text = "".join(cleaned_chars)

    # Clean whitespace while preserving structure
    if remove_extra_whitespace:
        text = re.sub(r"[\u00A0\u1680\u2000-\u200B\u202F\u205F\u3000]", " ", text)
        text = text.replace("\t", "    ")

        if preserve_structure:
            text = re.sub(r"\n\s*\n+", "\n\n", text)
            text = re.sub(r" +", " ", text)
            text = re.sub(r" *\n *", "\n", text)
        else:
            text = re.sub(r"\s+", " ", text)

    # Remove common PDF artifacts
    text = re.sub(r"^Page \d+\s*$", "", text, flags=re.MULTILINE | re.IGNORECASE)
    text = re.sub(r"^\d+\s*$", "", text, flags=re.MULTILINE)

    text = text.strip()
    while "\n\n\n" in text:
        text = text.replace("\n\n\n", "\n\n")

    return text

def normalize_mixed_language_text(text: str) -> str:
    """
    Normalize text that contains multiple languages/scripts
    """
    if not text:
        return ""

    has_rtl = any("\u0590" <= char <= "\u08ff" for char in text)

    if has_rtl:
        lines = text.split("\n")
        normalized_lines = []
        for line in lines:
            if any("\u0590" <= char <= "\u08ff" for char in line):
                line = "\u202d" + line + "\u202c"
            normalized_lines.append(line)
        text = "\n".join(normalized_lines)
    return text

def ensure_utf8_compatibility(text: str) -> str:
    """
    Ensure text is properly encoded for UTF-8 storage/transmission
    """
    try:
        text = text.encode("utf-8", errors="replace").decode("utf-8")
    except Exception as e:
        logger.warning(f"UTF-8 encoding issue: {e}")
    return text

def extract_tables_from_pdf(pdf_path: str) -> List[dict]:
    """
    Extract tables from PDF using pdfplumber
    """
    tables_data = []

    try:
        with pdfplumber.open(pdf_path) as pdf:
            for page_num, page in enumerate(pdf.pages, 1):
                tables = page.extract_tables()

                for table_num, table in enumerate(tables, 1):
                    if table and len(table) > 0:
                        try:
                            if len(table) > 1:
                                df = pd.DataFrame(table[1:], columns=table[0])
                            else:
                                df = pd.DataFrame(table)

                            table_text = df.to_string(index=False)

                            tables_data.append({
                                "page": page_num,
                                "table_number": table_num,
                                "raw_data": table,
                                "dataframe": df,
                                "text": table_text,
                            })

                            logger.info(f"Extracted table {table_num} from page {page_num}")

                        except Exception as e:
                            logger.warning(f"Failed to process table on page {page_num}: {e}")

    except Exception as e:
        logger.error(f"Error extracting tables from PDF: {e}")

    return tables_data

def extract_images_from_pdf(pdf_content: BytesIO) -> List[Tuple[int, Image.Image]]:
    """
    Extract all images from a PDF file
    """
    images = []

    try:
        pdf_content.seek(0)
        pdf_document = fitz.open(stream=pdf_content.read(), filetype="pdf")

        for page_num in range(len(pdf_document)):
            page = pdf_document[page_num]
            image_list = page.get_images()

            for img_index, img in enumerate(image_list):
                try:
                    xref = img[0]
                    pix = fitz.Pixmap(pdf_document, xref)

                    if pix.n - pix.alpha < 4:
                        img_data = pix.tobytes("png")
                    else:
                        pix = fitz.Pixmap(fitz.csRGB, pix)
                        img_data = pix.tobytes("png")

                    img = Image.open(BytesIO(img_data))
                    images.append((page_num + 1, img))

                    logger.info(f"Extracted image from page {page_num + 1}")

                except Exception as e:
                    logger.warning(f"Failed to extract image {img_index} from page {page_num + 1}: {e}")
                finally:
                    pix = None

        pdf_document.close()
        logger.info(f"Total images extracted: {len(images)}")

    except Exception as e:
        logger.error(f"Image extraction failed: {e}")

    return images

def preprocess_image_for_ocr(image: Image.Image) -> Image.Image:
    """
    Preprocess image to improve OCR accuracy
    """
    try:
        opencv_image = cv2.cvtColor(np.array(image), cv2.COLOR_RGB2BGR)
        gray = cv2.cvtColor(opencv_image, cv2.COLOR_BGR2GRAY)
        _, thresh = cv2.threshold(gray, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU)
        denoised = cv2.fastNlMeansDenoising(thresh)
        return Image.fromarray(denoised)
    except Exception as e:
        logger.warning(f"Image preprocessing failed: {e}, using original image")
        return image

def extract_text_from_pdf_enhanced(file: BytesIO) -> dict[str, any]:
    """
    Enhanced PDF extraction that includes:
    1. Regular text extraction
    2. Table extraction
    3. Image extraction with OCR
    """
    result = {"text": "", "tables": [], "images_ocr": [], "combined_text": ""}

    tmp_file_path = None

    try:
        # Save to temp file for processing
        with tempfile.NamedTemporaryFile(suffix=".pdf", delete=False) as tmp_file:
            file.seek(0)
            tmp_file.write(file.read())
            tmp_file_path = tmp_file.name

        # 1. Extract regular text using existing parser
        pdf_doc = parser.load(tmp_file_path)
        extracted_text = [
            word.text
            for _, page in pdf_doc.iterate_pages()
            for word in page.iterate_cells(unit_type=TextCellUnit.LINE)
        ]
        result["text"] = "\n".join(extracted_text).strip()

        # Close the parser's document
        pdf_doc = None

        # 2. Extract tables
        tables_data = extract_tables_from_pdf(tmp_file_path)
        if tables_data:
            logger.info(f"Found {len(tables_data)} tables in PDF")
            table_texts = []
            for table in tables_data:
                table_header = f"\n--- Table {table['table_number']} (Page {table['page']}) ---\n"
                table_texts.append(table_header + table["text"])
            result["tables"] = table_texts

        # 3. Extract images and run OCR
        file.seek(0)
        images = extract_images_from_pdf(file)

        if images:
            logger.info(f"Found {len(images)} images in PDF, running OCR...")
            ocr_texts = []

            for page_num, image in images:
                try:
                    processed_image = preprocess_image_for_ocr(image)
                    ocr_text = pytesseract.image_to_string(
                        processed_image, lang="eng+chi_sim+chi_tra+ara+jpn+kor"
                    )

                    if ocr_text.strip():
                        ocr_header = f"\n--- Image from Page {page_num} ---\n"
                        ocr_texts.append(ocr_header + ocr_text)

                except Exception as e:
                    logger.error(f"OCR failed for image on page {page_num}: {e}")

            result["images_ocr"] = ocr_texts

        # 4. Combine all extracted content
        all_parts = []

        if result["text"]:
            all_parts.append("=== DOCUMENT TEXT ===\n" + result["text"])

        if result["tables"]:
            all_parts.append("\n\n=== TABLES ===\n" + "\n".join(result["tables"]))

        if result["images_ocr"]:
            all_parts.append("\n\n=== TEXT FROM IMAGES ===\n" + "\n".join(result["images_ocr"]))

        combined = "\n\n".join(all_parts)

        # Apply comprehensive cleaning
        result["combined_text"] = clean_text(combined)
        result["combined_text"] = normalize_mixed_language_text(result["combined_text"])
        result["combined_text"] = ensure_utf8_compatibility(result["combined_text"])

    except Exception as e:
        logger.exception(f"Error in enhanced PDF extraction: {e}")
        raise

    finally:
        # Clean up temp file
        if tmp_file_path and os.path.exists(tmp_file_path):
            try:
                import time
                time.sleep(0.1)
                os.unlink(tmp_file_path)
            except Exception as e:
                logger.warning(f"Could not delete temp file {tmp_file_path}: {e}")

    return result
