# Input Handling
## general
In general, inputs are handle at the lowest node that parents all of the nodes that will read the input, the lowest common denominator if you will. Lets say two nodes reads the input 'f' and these two nodes have different parents, but have the same grandparent. Then the grandparent , and only the grandparent, will look for the 'f', then pass the input down depending on the situation. This methods allows use to easy control inputs that have a lot of functionality but only at relevant times. For example the 'left click' will be used for selecting characters, tiles, items, menus, ect. How does the character decide whether its being click to be selected, or being clicked as the target of an action. It will either need to have its own state (Not ideal as it will need to know information not really relevant to the child, Why should the character node know that the tile selector is active), or we handle conflicts by having the child nodes talk to each other (Also not ideal, as you will either have messy connections, or let the common parent decide - which is just a more complicated form of what we are doing)
## Left Click
### Selecting
We will use left click for selections for characters, tiles, items menuing, etc.
There will be selectors services that will aid with selecting only characters, or only tiles, or only items, and so on. Only one selector will be active at a time
Clicking on a character will open a menu for the available actions the character can take, most common of which will be 'move' or 'attack'. This will trigger the Action Selector, so the next click will be looking just for these options. If no action was clicked, it cancels the Selector and goes back to normal. Else the appropriate selector becomes active. For example if the 'move' action gets clicked, the tile selector becomes active. If 'attack' gets selected, The character selector becomes active.
```mermaid
flowchart TD
HUD_Elements --Yes-->TBD
LeftClick-->HUD_Elements
HUD_Elements --No-->Active_Gui_Service
Active_Gui_Service--No Active Gui Selector-->Unit_Clicked
subgraph Selectors
Action_Selector
Character_Selector
Tile_Selector
Item_Selector
Action_Selector--Action Clicked-->E1([Load Appropriate Selector For Action])
Character_Selector & Tile_Selector & Item_Selector -- Valid Selection --> E2((Perform Action))
Character_Selector & Tile_Selector & Item_Selector -- Invalid Selection --> E3((Cancel))
end
Active_Gui_Service--Active Gui Selector-->Selectors
Unit_Clicked--Yes-->Is_Selectable?
Is_Selectable?--Yes-->E4((Load Action Selector))
Is_Selectable?--No-->E5((Do Nothing))
Unit_Clicked--No---->E5
```
## Right Click
Subject to change
### Cancel Click
if there are any active selectors, cancel them. unselects the currently selected character
### Info Click
displays information of a character or tile
Since this only really gives information, and doesn't change the state, it might be fine to read input at the child level.
