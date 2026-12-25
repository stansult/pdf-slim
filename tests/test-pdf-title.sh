#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

project_dir=$(cd "$(dirname "$0")/.." && pwd)
test_dir=$(mktemp -d "${TMPDIR:-/tmp}/pdf-slim-title-test.XXXXXX")
trap 'rm -rf -- "$test_dir"' EXIT
export PDF_SLIM_STATE_DIR=$test_dir/state

title='Café & (Résumé)'
title_hex=FEFF00430061006600E90020002600200028005200E900730075006D00E90029
xmp_title='Café &amp; (Résumé)'

for fixture in titled untitled xmp-only; do
    input=$test_dir/$fixture.pdf
    output=$test_dir/$fixture-result.pdf
    gs_args=(-q -dBATCH -dNOPAUSE -sDEVICE=pdfwrite "-sOutputFile=$input")
    case $fixture in
        titled) gs_args+=(-c "[ /Title <$title_hex> /DOCINFO pdfmark") ;;
        untitled) gs_args+=(-dOmitXMP) ;;
        xmp-only)
            gs_args+=(-c '
                [ /_objdef {TitleXMP} /type /stream /OBJ pdfmark
                [ {TitleXMP} << /Type /Metadata /Subtype /XML >> /PUT pdfmark
                [ {TitleXMP} (<x:xmpmeta xmlns:x="adobe:ns:meta/">
<rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
<rdf:Description rdf:about="" xmlns:dc="http://purl.org/dc/elements/1.1/">
<dc:title><rdf:Alt><rdf:li xml:lang="fr">Autre titre</rdf:li>
<rdf:li xml:lang="x-default">R&#233;sum&#233; &amp; Plan</rdf:li>
</rdf:Alt></dc:title></rdf:Description></rdf:RDF></x:xmpmeta>) /PUT pdfmark
                [ {Catalog} << /Metadata {TitleXMP} >> /PUT pdfmark')
            ;;
    esac
    gs "${gs_args[@]}" -c '
        << /PageSize [144 144] >> setpagedevice
        /row 200 string def
        0 1 199 { row exch 240 put } for
        144 144 scale
        200 200 8 [200 0 0 -200 0 200] { row } image
        showpage'
    # Independently check that the test PDF has one image and the intended title.
    pdfimages -list "$input" | awk '$3 == "image" { n++ } END { exit !(n == 1) }'
    info=$(pdfinfo -enc UTF-8 "$input")
    if [[ $fixture == titled ]]; then
        [[ $(sed -n 's/^Title:[[:blank:]]*//p' <<<"$info") == "$title" ]]
        xmp=$(pdfinfo -meta "$input")
        grep -Fq ">$xmp_title<" <<<"$xmp"
    else
        if grep -q '^Title:' <<<"$info"; then
            printf '%s\n' 'untitled fixture unexpectedly has a PDF title' >&2
            exit 1
        fi
        xmp=$(pdfinfo -meta "$input")
        if [[ $fixture == xmp-only ]]; then
            grep -Fq '>R&#233;sum&#233; &amp; Plan<' <<<"$xmp"
        else
            [[ -z $xmp ]]
        fi
    fi

    "$project_dir/pdf-slim.sh" -i "$input" -o "$output" \
        --clean-scan --preserve-metadata none >/dev/null
    info=$(pdfinfo -enc UTF-8 "$output")
    xmp=$(pdfinfo -meta "$output")
    if [[ $fixture == titled ]]; then
        if [[ $(sed -n 's/^Title:[[:blank:]]*//p' <<<"$info") != "$title" ]]; then
            printf '%s\n' 'scan cleanup did not preserve the original PDF title' >&2
            exit 1
        fi
        grep -Fq ">$xmp_title<" <<<"$xmp"
    elif [[ $fixture == xmp-only ]]; then
        [[ $(sed -n 's/^Title:[[:blank:]]*//p' <<<"$info") == 'Résumé & Plan' ]]
        grep -Fq '>Résumé &amp; Plan<' <<<"$xmp"
    else
        if grep -q '^Title:' <<<"$info" || grep -q '<dc:title' <<<"$xmp"; then
            printf '%s\n' 'scan cleanup added a title to an untitled PDF' >&2
            exit 1
        fi
    fi
done
printf '%s\n' 'PDF title tests passed'
