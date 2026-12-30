if meson.is_cross_build()
    subdir_done()
endif

test('test-staging',
    find_program('test_staging.sh'),
    args: [
        meson.source_root(),
        meson.build_root(),
        freedesktop_org_xml,
        update_mime_database,
        xdgmime_print_mime_data.path(),
    ]
)

test('Fixture registration', find_program('sh'),
    workdir: meson.current_source_dir() / 'mime-detection',
    args: ['-c', '''
        for file in * .[!.]* ..?*; do
            case "$file" in list|tree-list|vrt-point.csv) continue ;; esac
            [ -f "$file" ] && printf '%s\n' "$file"
        done | awk 'FILENAME == "list" {listed[$1]=1; next}
            !($0 in listed) {print "Unlisted fixture: " $0; failed=1}
            END {exit failed}' list -
    '''],
)

test('test-mime',
    find_program('test_mime.sh'),
    args: [
        meson.source_root(),
        meson.build_root(),
        freedesktop_org_xml,
        update_mime_database,
        xdgmime_test_mime_data.path(),
        xdgmime_test_mime.path(),
        test_tree_magic.full_path(),
    ],
)

run_target('check-generic-icons',
    command: [ find_program('test_generic_icons.sh'), freedesktop_org_xml ],
)

test('No duplicate mime-types',
    find_program('test_duplicate_mime_types.sh'),
    args: freedesktop_org_xml,
)

test('Single spelling case',
    find_program('test_case.py'),
    args: freedesktop_org_xml,
)

test('Sanity check sub-class-of',
    find_program('test_sub_class_ofs.py'),
    args: freedesktop_org_xml,
)

test('xmllint freedesktop.org.xml',
    xmllint,
    args: [ '--noout', '--valid', freedesktop_org_xml, ],
)

test('Case sensitivity',
    find_program('test-case-sensitivity.sh'),
)

if get_option('build-tools')
    test('update-mime-database',
        update_mime_database,
        args: meson.current_source_dir() / 'mime-db-tests',
    )

    test('String mask length',
        find_program('test_string_mask.sh'),
        args: [ update_mime_database, freedesktop_org_xml, ],
    )
endif

its20_elements_rng = meson.source_root() / 'data/its/its20-elements.rng'
shared_mime_info_its = meson.source_root() / 'data/its/shared-mime-info.its'

test('ITS validation',
     xmllint,
     args: [ '--noout', '--relaxng', its20_elements_rng, shared_mime_info_its, ],
)
