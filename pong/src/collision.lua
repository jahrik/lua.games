return function(rectA, rectB)
  return rectA.x+rectA.width > rectB.x and rectA.x < rectB.x+rectB.width and rectA.y+rectA.height > rectB.y and rectA.y < rectB.y+rectB.height
end
