# Admit Card Generator (Flutter Desktop)

## Project Overview

The Admit Card Generator is a desktop application built with **Flutter**
for Windows and macOS. It helps schools quickly create, customize,
generate, and print examination admit cards for students. The
application supports both individual and bulk admit card generation,
reducing manual work and saving time.

## Objectives

-   Create examination admit cards for individual students.
-   Generate admit cards for an entire class at once.
-   Allow users to customize the admit card layout and content.
-   Add student photographs and school logo.
-   Preview admit cards before printing.
-   Print one or multiple admit cards directly from the application.
-   Provide an easy-to-use desktop interface.

## Features

### Student Management

-   Add, edit, and delete student records.
-   Store student information such as:
    -   Student Name
    -   Roll Number
    -   Class
    -   Section
    -   Registration Number
    -   Date of Birth (optional)
    -   Parent/Guardian Name (optional)

### Photo Management

-   Upload student photographs.
-   Upload school logo.
-   Replace or remove images when needed.

### Admit Card Customization

Users can edit: - School name - School address - Examination name -
Academic year - Exam center - Instructions - Signature areas -
Subjects - Exam dates - Layout and formatting

### Bulk Admit Card Generation

-   Generate admit cards for all students in a selected class.
-   Generate admit cards for selected students only.
-   Automatically fill student information into the template.

### Preview

-   View admit cards before printing.
-   Zoom in and out.
-   Verify information before finalizing.

### Printing

-   Print a single admit card.
-   Print multiple admit cards in one operation.
-   Support standard paper sizes (A4 and Letter).

## Suggested Modules

1.  Dashboard
2.  Student Management
3.  Admit Card Template Editor
4.  Photo Manager
5.  Bulk Generator
6.  Preview
7.  Print Manager
8.  Settings

## Functional Requirements

-   User can add student information.
-   User can import student data from CSV.
-   User can upload student photos.
-   User can edit admit card contents.
-   User can save templates.
-   User can generate admit cards individually or in bulk.
-   User can preview admit cards.
-   User can print admit cards.

## Non-Functional Requirements

-   Simple and responsive interface.
-   Fast admit card generation.
-   Reliable printing.
-   Easy maintenance.
-   Cross-platform support using Flutter Desktop.
-   Secure local data storage.

## Suggested Flutter Packages

-   file_picker
-   image_picker (desktop support)
-   printing
-   pdf
-   excel or csv
-   shared_preferences
-   path_provider

## Future Enhancements

-   QR code on admit cards.
-   Barcode support.
-   Export as PDF.
-   Multiple admit card templates.
-   School profile management.
-   User login and role management.
-   Automatic student import from school systems.

## Target Platform

-   Windows
-   macOS

## Development Technology

-   Flutter (Desktop)
-   Dart
-   Local database (SQLite) for storing student records
