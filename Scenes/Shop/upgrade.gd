extends FoldableContainer

var shop: Control
var upgrade_name := ""
var level := 0
var affects := []
var effects := []
var cost := 0

func set_up() -> void:
	title = upgrade_name
	name = upgrade_name + "%d" % level
	$Box/Level.text = "Level %d" % level
	
	for i in range(len(effects)):
		var affect = $Temp.duplicate(true)
		affect.text = affects[i]
		$Box/Stats.add_child(affect)
		
		var effect = $Temp.duplicate(true)
		effect.text = "%.2f" % effects[i]
		$Box/Stats.add_child(effect)
	
	$Box/Bottom/Cost.text =  "%d" % cost

func update() -> void:
	if shop.racer.money < cost:
		$Box/Bottom/Buy.disabled = true

func close() -> void:
	$Box/Bottom/Buy.disabled = true
	fold()

func _on_buy_pressed() -> void:
	close()
	shop.racer.money -= cost
	shop.apply_upgrade(title, level)
	shop.update()

func attempt_buy(budget: int) -> bool:
	if budget >= cost:
		_on_buy_pressed()
		return true
	return false
