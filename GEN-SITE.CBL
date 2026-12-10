       IDENTIFICATION DIVISION.
       PROGRAM-ID. GenerateSite.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT InputFile ASSIGN TO 'FILE-LIST.DAT'
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT HtmlFile ASSIGN TO 'index.html'
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT ReadmeFile ASSIGN TO 'README.md'
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD InputFile.
       01 InputRecord PIC X(256).
       FD HtmlFile.
       01 HtmlRecord PIC X(1024).
       FD ReadmeFile.
       01 ReadmeRecord PIC X(600).

       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE 'N'.
           88 End-Of-File VALUE 'Y'.
           88 Not-End-Of-File VALUE 'N'.
       01 File-Name PIC X(256).
       01 Name-Len PIC 9(4) COMP.
       01 Name-Suffix-4 PIC X(4).
       01 Name-Suffix-5 PIC X(5).
       01 IMAGE-FLAG PIC X VALUE 'N'.
           88 Image-File VALUE 'Y'.
           88 Not-Image-File VALUE 'N'.

       PROCEDURE DIVISION.
      *> cobol-lint CL002 main-procedure
       Main-Procedure.
           OPEN INPUT InputFile
           OPEN OUTPUT HtmlFile
           OPEN OUTPUT ReadmeFile
           PERFORM Write-Header
           PERFORM UNTIL End-Of-File
               READ InputFile
                   AT END
                       SET End-Of-File TO TRUE
                   NOT AT END
                       PERFORM Write-Element
               END-READ
           END-PERFORM
           PERFORM Write-Footer
           CLOSE InputFile
           CLOSE HtmlFile
           CLOSE ReadmeFile
           STOP RUN.

       Write-Header.
           MOVE '<!DOCTYPE html>' TO HtmlRecord
           WRITE HtmlRecord
           MOVE "<html lang='ja'>" TO HtmlRecord
           WRITE HtmlRecord
           MOVE '<head>' TO HtmlRecord
           WRITE HtmlRecord
           MOVE "<meta charset='utf-8'>" TO HtmlRecord
           WRITE HtmlRecord
           MOVE '<title>TOROMapArchive</title>' TO HtmlRecord
           WRITE HtmlRecord
           MOVE '</head>' TO HtmlRecord
           WRITE HtmlRecord
           MOVE '<body>' TO HtmlRecord
           WRITE HtmlRecord
           MOVE '<h1>TOROMapArchive</h1>' TO HtmlRecord
           WRITE HtmlRecord.

       Write-Footer.
           MOVE '</body>' TO HtmlRecord
           WRITE HtmlRecord
           MOVE '</html>' TO HtmlRecord
           WRITE HtmlRecord.

       Write-Element.
           MOVE FUNCTION TRIM(InputRecord) TO File-Name
           IF File-Name = SPACES
               EXIT PARAGRAPH
           END-IF
           PERFORM Check-Image-File
           IF Not-Image-File
               EXIT PARAGRAPH
           END-IF
           MOVE SPACES TO HtmlRecord
           STRING
               "<h2><a href='" DELIMITED BY SIZE
               FUNCTION TRIM(File-Name) DELIMITED BY SIZE
               "'>" DELIMITED BY SIZE
               FUNCTION TRIM(File-Name) DELIMITED BY SIZE
               '</a></h2>' DELIMITED BY SIZE
               INTO HtmlRecord
           END-STRING
           WRITE HtmlRecord
           MOVE SPACES TO HtmlRecord
           STRING
               "<p><a href='" DELIMITED BY SIZE
               FUNCTION TRIM(File-Name) DELIMITED BY SIZE
               "'><img src='" DELIMITED BY SIZE
               FUNCTION TRIM(File-Name) DELIMITED BY SIZE
               "' alt='" DELIMITED BY SIZE
               FUNCTION TRIM(File-Name) DELIMITED BY SIZE
               "'></a></p>" DELIMITED BY SIZE
               INTO HtmlRecord
           END-STRING
           WRITE HtmlRecord
           MOVE SPACES TO ReadmeRecord
           STRING
               '## [' DELIMITED BY SIZE
               FUNCTION TRIM(File-Name) DELIMITED BY SIZE
               '](' DELIMITED BY SIZE
               FUNCTION TRIM(File-Name) DELIMITED BY SIZE
               ')' DELIMITED BY SIZE
               INTO ReadmeRecord
           END-STRING
           WRITE ReadmeRecord.

       Check-Image-File.
           SET Not-Image-File TO TRUE
           COMPUTE Name-Len =
               FUNCTION LENGTH(FUNCTION TRIM(File-Name))
           IF Name-Len >= 5
               MOVE File-Name(Name-Len - 3:4) TO Name-Suffix-4
               IF Name-Suffix-4 = '.png'
                   OR Name-Suffix-4 = '.jpg'
                   OR Name-Suffix-4 = '.gif'
                   SET Image-File TO TRUE
               END-IF
           END-IF
           IF Name-Len >= 6
               MOVE File-Name(Name-Len - 4:5) TO Name-Suffix-5
               IF Name-Suffix-5 = '.jpeg'
                   SET Image-File TO TRUE
               END-IF
           END-IF.
