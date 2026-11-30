
extends SceneTree

var regex := RegEx.new()
var errors: Array[String] = []

func _initialize() -> void:
    regex.compile('preload\\s*\\(\\s*["\']([^"\']+)["\']\\s*\\)')
    call_deferred("_run_tests")


func _run_tests() -> void:
    scan_directory("res://")

    if errors.is_empty():
        print("SUCESSO: Todos os caminhos de preload são válidos.")
        quit(0)
    else:
        for error in errors:
            push_error(error)

        quit(1)


func scan_directory(path: String) -> void:
    var dir := DirAccess.open(path)

    if dir == null:
        return

    dir.list_dir_begin()

    var file_name := dir.get_next()

    while file_name != "":
        if file_name.begins_with("."):
            file_name = dir.get_next()
            continue

        var full_path := path.path_join(file_name)

        if dir.current_is_dir():
            scan_directory(full_path)
        elif file_name.ends_with(".gd"):
            check_script(full_path)

        file_name = dir.get_next()

    dir.list_dir_end()


func check_script(path: String) -> void:
    var source := FileAccess.get_file_as_string(path)
    var matches := regex.search_all(source)

    for match_result in matches:
        var resource_path := match_result.get_string(1)

        if not ResourceLoader.exists(resource_path):
            errors.append(
                "Preload inválido em %s: %s" % [path, resource_path]
            )
