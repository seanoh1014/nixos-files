{ lib, config, pkgs, ... }:

{
  programs.zathura = {
    enable = true;
    package = pkgs.zathura;
    extraConfig = ''
      set default-fg                "#4C4F69"
      set default-bg 	            "#EFF1F5"

      set completion-bg		          "#CCD0DA"
      set completion-fg		          "#4C4F69"
      set completion-highlight-bg	  "#575268"
      set completion-highlight-fg	  "#4C4F69"
      set completion-group-bg		    "#CCD0DA"
      set completion-group-fg		    "#1E66F5"

      set statusbar-fg		          "#4C4F69"
      set statusbar-bg		          "#CCD0DA"

      set notification-bg		        "#CCD0DA"
      set notification-fg		        "#4C4F69"
      set notification-error-bg	    "#CCD0DA"
      set notification-error-fg	    "#D20F39"
      set notification-warning-bg	  "#CCD0DA"
      set notification-warning-fg	  "#FAE3B0"

      set inputbar-fg			      "#4C4F69"
      set inputbar-bg 		          "#CCD0DA"

      set recolor-lightcolor	      "#EFF1F5"
      set recolor-darkcolor		      "#4C4F69"

      set index-fg			            "#4C4F69"
      set index-bg			            "#EFF1F5"
      set index-active-fg		        "#4C4F69"
      set index-active-bg		        "#CCD0DA"

      set render-loading-bg		      "#EFF1F5"
      set render-loading-fg		      "#4C4F69"

      set highlight-color		        "#575268"
      set highlight-fg                  "#EA76CB"
      set highlight-active-color	    "#EA76CB"
     '';
  };

  # Display-only EPUB styling; keep emphasis and heading sizes intact.
  xdg.configFile."zathura/epub.css".text = ''
    @page { margin: 24pt !important; }
    body {
      font-family: serif !important;
      font-size: 10pt !important;
      line-height: 1.5 !important;
      text-align: left !important;
      margin: 0 !important;
      padding: 0 !important;
    }
    div.margin { margin: 0 !important; }
    p {
      line-height: 1.5 !important;
      text-align: left !important;
      margin: 0 0 0.75em 0 !important;
      text-indent: 0 !important;
    }
    h1, h2, h3, h4, h5, h6 {
      font-family: sans-serif !important;
      line-height: 1.25 !important;
      margin: 1.2em 0 0.5em 0 !important;
      page-break-after: avoid !important;
    }
    /* This book exports headings as paragraphs rather than heading tags. */
    p.Chapter-Start {
      font-size: 1.8em !important;
      font-weight: bold !important;
      line-height: 1.2 !important;
      text-decoration: none !important;
      text-transform: none !important;
      margin: 0 0 1em 0 !important;
    }
    p.Headings_heading-4, p.Headings_heading-4-after-3 {
      font-size: 1.3em !important;
      font-weight: bold !important;
      line-height: 1.25 !important;
      text-transform: none !important;
      margin: 1.2em 0 0.5em 0 !important;
    }
    p.Headings_heading-5, p.Headings_heading-5-after-4 {
      font-size: 1.1em !important;
      font-weight: bold !important;
      line-height: 1.3 !important;
      margin: 1em 0 0.5em 0 !important;
    }
    ul, ol { margin: 0.4em 0 1em 0 !important; padding-left: 1.5em !important; }
    li {
      line-height: 1.45 !important;
      margin: 0 0 0.3em 0 !important;
      text-align: left !important;
    }
    p.Imageline { font-size: 1em !important; margin: 0.8em 0 !important; }
    img, svg { max-width: 100% !important; height: auto !important; }
    table { max-width: 100% !important; }
    pre, code { font-family: monospace !important; white-space: pre-wrap !important; }
  '';
}
