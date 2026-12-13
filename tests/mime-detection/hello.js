#!/usr/bin/env gjs

imports.gi.versions.Gtk = "3.0";
Gtk = imports.gi.Gtk;

Gtk.init(null);
let win = new Gtk.Window();
win.connect("delete-event", Gtk.main_quit);
let label = new Gtk.Label();
label.set_text("Hello, world");
win.add(label);
win.show_all();
Gtk.main();
