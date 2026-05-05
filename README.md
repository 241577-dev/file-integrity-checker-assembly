# file-integrity-checker-assembly
A simple File Integrity Checker written in x86 Assembly language.  It calculates and stores a hash of a file and later verifies if the file has been modified.
# File Integrity Checker (Assembly)

## 📌 Description

This project is a simple file integrity monitoring system written in x86 Assembly language.

It calculates a hash of a file (`data.txt`) and stores it in a database file (`shadow.db`). Later, it verifies if the file has been modified.

## ⚙️ Features

* Save baseline hash of a file
* Verify file integrity
* Detect file tampering
* Simple menu-based interface

## 🛠️ How it works

1. User selects **PROTECT**

   * Program calculates hash of `data.txt`
   * Saves it in `shadow.db`

2. User selects **VERIFY**

   * Program recalculates hash
   * Compares with stored hash
   * Shows:

     * SECURE → if same
     * ALERT → if modified

## 📂 Files Used

* `data.txt` → Target file
* `shadow.db` → Stores hash

## 📚 Concepts Used

* File handling (INT 21h)
* Hashing (basic algorithm)
* Assembly programming

## 🚀 Author

Haseeb Ahsan
