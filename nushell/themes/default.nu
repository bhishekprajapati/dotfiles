export def main [] {
  return {
    binary: '#818CF8'
    block: '#4F7CFF'
    cell-path: '#8B88A8'
    closure: '#2DD4E6'
    custom: '#D6D4E8'
    duration: '#7C9BFF'
    float: '#67E8F9'
    glob: '#8B88A8'
    int: '#A78BFA'
    list: '#7DD3FC'
    nothing: '#67E8F9'
    range: '#7C9BFF'
    record: '#2DD4E6'
    string: '#7DD3FC'
    bool: {|| if $in { '#7DD3FC' } else { '#7C9BFF' } }
    datetime: {|| (date now) - $in
    | if $in < 1hr {
      {fg: '#67E8F9', attr: 'b'}
    } else if $in < 6hr {
      '#67E8F9'
    } else if $in < 1day {
      '#7C9BFF'
    } else if $in < 3day {
      '#7DD3FC'
    } else if $in < 1wk {
      {fg: '#7DD3FC', attr: 'b'}
    } else if $in < 6wk {
      '#2DD4E6'
    } else if $in < 52wk {
      '#4F7CFF'
    } else { '#4A4768' } }
    filesize: {|e|
      if $e == 0b {
        '#8B88A8'
      } else if $e < 1mb {
        '#2DD4E6'
      } else {{fg: '#7C9BFF'}}
    }
    shape_and: {fg: '#818CF8', attr: 'b'}
    shape_binary: {fg: '#818CF8', attr: 'b'}
    shape_block: {fg: '#4F7CFF', attr: 'b'}
    shape_bool: '#2DD4E6'
    shape_closure: {fg: '#2DD4E6', attr: 'b'}
    shape_custom: '#7DD3FC'
    shape_datetime: {fg: '#2DD4E6', attr: 'b'}
    shape_directory: '#7C9BFF'
    shape_external: '#A78BFA'
    shape_external_resolved: '#A5B4FC'
    shape_externalarg: {fg: '#7DD3FC', attr: 'b'}
    shape_filepath: '#A78BFA'
    shape_flag: {fg: '#7C9BFF', attr: 'b'}
    shape_float: {fg: '#67E8F9', attr: 'b'}
    shape_garbage: {fg: '#F4F3FB', bg: '#FF4D6D', attr: 'b'}
    shape_glob_interpolation: {fg: '#2DD4E6', attr: 'b'}
    shape_globpattern: {fg: '#2DD4E6', attr: 'b'}
    shape_int: {fg: '#818CF8', attr: 'b'}
    shape_internalcall: {fg: '#7C9BFF', attr: 'b'}
    shape_keyword: {fg: '#67E8F9', attr: 'b'}
    shape_list: {fg: '#2DD4E6', attr: 'b'}
    shape_literal: '#4F7CFF'
    shape_match_pattern: '#7DD3FC'
    shape_matching_brackets: {attr: 'u'}
    shape_nothing: '#67E8F9'
    shape_operator: '#7C9BFF'
    shape_or: {fg: '#818CF8', attr: 'b'}
    shape_pipe: {fg: '#4F7CFF', attr: 'b'}
    shape_range: {fg: '#7C9BFF', attr: 'b'}
    shape_raw_string: {fg: '#8B88A8', attr: 'b'}
    shape_record: {fg: '#2DD4E6', attr: 'b'}
    shape_redirection: {fg: '#818CF8', attr: 'b'}
    shape_signature: {fg: '#7DD3FC', attr: 'b'}
    shape_string: '#7DD3FC'
    shape_string_interpolation: {fg: '#2DD4E6', attr: 'b'}
    shape_table: {fg: '#4F7CFF', attr: 'b'}
    shape_vardecl: {fg: '#7C9BFF', attr: 'u'}
    shape_variable: '#7C9BFF'
    foreground: '#D6D4E8'
    background: '#000000'
    cursor: '#FFFFFF'
    empty: '#4F7CFF'
    header: {fg: '#818CF8', attr: 'b'}
    hints: '#4A4768'
    leading_trailing_space_bg: {attr: 'n'}
    row_index: {fg: '#7C9BFF', attr: 'b'}
    search_result: {fg: '#000000', bg: '#2DD4E6'}
    separator: '#4A4768'
    selection: {fg: '#000000', bg: '#7C9BFF'}
    selection_cursor: {fg: '#000000', bg: '#4F7CFF', attr: 'b'}
    status_line_error: '#FF4D6D'
    semver: {fg: '#2DD4E6', attr: 'b'}
    semver-range: {fg: '#2DD4E6', attr: 'b'}
    binary_null_char: '#4A4768'
    binary_printable: {fg: '#2DD4E6', attr: 'b'}
    binary_whitespace: {fg: '#7DD3FC', attr: 'b'}
    binary_ascii_other: {fg: '#A78BFA', attr: 'b'}
    binary_non_ascii: {fg: '#7C9BFF', attr: 'b'}
  }
}

export def menu_style [] {
  {
    text: '#A5B4FC'
    selected_text: {fg: '#000000', bg: '#4F7CFF', attr: 'b'}
    description_text: '#8B88A8'
    match_text: {fg: '#2DD4E6', attr: 'u'}
    selected_match_text: {fg: '#000000', bg: '#4F7CFF', attr: 'bu'}
  }
}

export def ls_colors [] {
  [
    'rs=0'
    'fi=38;2;214;212;232'
    'di=1;38;2;79;124;255'
    'ln=38;2;45;212;230'
    'or=38;2;255;77;109'
    'mi=38;2;255;77;109'
    'ex=1;38;2;167;139;250'
    'pi=38;2;124;155;255'
    'so=38;2;129;140;248'
    'do=38;2;129;140;248'
    'bd=38;2;125;211;252'
    'cd=38;2;125;211;252'
    'su=1;38;2;0;0;0;48;2;255;77;109'
    'sg=1;38;2;0;0;0;48;2;124;155;255'
    'tw=1;38;2;0;0;0;48;2;45;212;230'
    'ow=1;38;2;79;124;255;48;2;20;20;43'
    'st=1;38;2;0;0;0;48;2;79;124;255'
    '*.md=38;2;125;211;252'
    '*.json=38;2;165;180;252'
    '*.toml=38;2;165;180;252'
    '*.yml=38;2;165;180;252'
    '*.yaml=38;2;165;180;252'
    '*.lock=38;2;74;71;104'
    '*.log=38;2;139;136;168'
    '*.png=38;2;129;140;248'
    '*.jpg=38;2;129;140;248'
    '*.jpeg=38;2;129;140;248'
    '*.svg=38;2;129;140;248'
    '*.zip=38;2;103;232;249'
    '*.tar=38;2;103;232;249'
    '*.gz=38;2;103;232;249'
    '*.zst=38;2;103;232;249'
  ] | str join ':'
}

export def --env "set color_config" [] {
  $env.config.color_config = (main)
  $env.LS_COLORS = (ls_colors)
  let style = (menu_style)
  $env.config.menus = $env.config.menus | each {|menu| $menu | upsert style ($menu.style? | default {} | merge $style) }
  $env.config.explore = {
    status: {
      success: {fg: '#000000', bg: '#4F7CFF'}
      error: {fg: '#F4F3FB', bg: '#FF4D6D'}
    }
    selected_cell: {fg: '#000000', bg: '#7C9BFF'}
    highlight: {fg: '#000000', bg: '#2DD4E6'}
  }
}

# Update terminal colors
export def "update terminal" [] {
  let theme = (main)

  # Set terminal colors
  let osc_screen_foreground_color = '10;'
  let osc_screen_background_color = '11;'
  let osc_cursor_color = '12;'

  $"
    (ansi -o $osc_screen_foreground_color)($theme.foreground)(char bel)
    (ansi -o $osc_screen_background_color)($theme.background)(char bel)
    (ansi -o $osc_cursor_color)($theme.cursor)(char bel)
    "
  # Line breaks above are just for source readability
  # but create extra whitespace when activating. Collapse
  # to one line and print with no-newline
  | str replace --all "\n" ''
  | print -n $"($in)\r"
}

export module activate {
  export-env {
    set color_config
    update terminal
  }
}

# Activate the theme when sourced
use activate
