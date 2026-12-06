# RBscriptAPI
___
This API, brings some GDscript CharacterBody3D functions to Roblox!
___
This API uses metatables, is very simple and I recommend using RunService, anyways here's every function :

**CharacterBody3D**
``` lua
is_on_floor()
move_and_slide() --NEEDS RUNSERVICE.HEARTBEAT
get_vector()
is_action_pressed()
is_action_just_pressed()
get_floor_normal()
get_wall_normal()
is_on_floor_only()
is_on_wall_only()
is_on_ceiling_only()
is_on_ceiling()
is_looking_at_wall()
is_on_wall()
```
**Math**
``` lua
clamp(value,min,max)
lerp(from,to,weight)
deg_to_rad(deg)
rad_to_deg(rad)
move_toward(from,to,delta) --NEEDS RUNSERVICE.HEARTBEAT
```

___
**Things**
However, this is only ported to PC, if you want to port this API to more devices you can pull a commit on the github!

This have bugs,  if you see a bug, you can report it or fix it to make this API better!

I also had left some templates for you to use in the `SomeTemplates` folder.
___
**GUIDE**
it's highly recommended using runservice for checking every time these functions, especially their heartbeat one, heres an example:
```` lua
Runservice.Heartbeat:Connect(function()
  if player:is_on_floor() then
    print("Is on floor!")
  end
)
````
anyways you can use these functions outside of any Runservice thing like this :
```` lua
if player:is_on_floor() then
  print("is on floor!")
end
````

For move_and_slide() you need to put the model, and the velocity in the function of heartbeat of runservice, for example to change
the velocity you do Model.Velocity = Vector3.new(0,0,0), you can change the velocity.Z, .Y and .X to change the velocity in the respective axis wich only needs an integer.
Also you need to block the player default controllers, wich i had left an script wich you can use to disable them.
If the script doesn't work you will need to select properties of "Workspace" in the explorer, then search PlayerScriptsUseInputActionSystem and disable it.
