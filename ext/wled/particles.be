# Particle physics and drawing for WLED PS effects (FXparticleSystem.cpp, EUPL-1.2).
# Positions in 1/64 pixel units (signed 32-bit), velocities signed 16-bit. Life and
# initial life are bytes, hue and size one byte each. Life 0 denotes a free slot.
# Pools are reused, capped at 48 particles (768 bytes); collision effects use 24.
import math
class Pool
  var b, n, w, h, xmax, ymax, cursor, sound, wrapx, wrapy
  def init(e, limit, audio)
    self.n = math.min(limit, math.max(4, e.len*2))
    self.w = e.frame.width() self.h = e.frame.height()
    self.xmax = (self.w-1)*64 self.ymax = (self.h-1)*64
    self.b = bytes() self.b.resize(self.n*16)
    self.cursor = 0 self.wrapx = false self.wrapy = false
    if audio self.sound = compile(e.PKG + "sound.be", "file", true)() end
  end
  # Returns the byte offset of the new particle or -1 if the pool is full.
  def spawn(x,y,vx,vy,hue,life,magnitude)
    var b = self.b, i = 0
    while i < self.n
      var at = self.cursor*16
      self.cursor = (self.cursor+1)%self.n
      if !b[at+12]
        b.set(at,x,4) b.set(at+4,y,4)
        b.set(at+8,vx,2) b.set(at+10,vy,2)
        life = math.max(1,math.min(255,life))
        b[at+12] = life b[at+13] = life b[at+14] = hue & 255 b[at+15] = math.max(0,math.min(255,magnitude))
        return at
      end
      i += 1
    end
    return -1
  end
  # Set a particle's velocity from an 8-bit circle and a speed in subpixels per frame.
  def emit(e,x,y,angle,speed,hue,life,magnitude)
    return self.spawn(x,y,(e.sin8(angle+64)-128)*speed/128,(e.sin8(angle)-128)*speed/128,hue,life,magnitude)
  end
  # Round toward the nearest integer symmetrically; small accelerations must survive drag.
  static def damp(v, drag)
    return v < 0 ? -((-v*drag+128)/256) : (v*drag+128)/256
  end
  # Boundary modes per axis: 0 kill, 1 bounce, 2 wrap. A single-pixel axis stays at zero.
  def advance(ax,ay,drag,bx,by,hardness)
    self.wrapx = bx == 2 self.wrapy = by == 2
    var b = self.b, at = 0
    while at < size(b)
      var life = b[at+12]
      if life
        var vx = math.max(-4096,math.min(4096,self.damp(b.geti(at+8,2)+ax,drag)))
        var vy = math.max(-4096,math.min(4096,self.damp(b.geti(at+10,2)+ay,drag)))
        var x = b.geti(at,4)+vx, y = b.geti(at+4,4)+vy
        life -= 1
        if !self.xmax x = 0 vx = 0
        elif x < 0 || x > self.xmax
          if bx == 2
            var span = self.xmax+64
            x = ((x%span)+span)%span
          elif bx == 1 x = x < 0 ? 0 : self.xmax vx = -vx*hardness/255
          else life = 0 end
        end
        if !self.ymax y = 0 vy = 0
        elif y < 0 || y > self.ymax
          if by == 2
            var span = self.ymax+64
            y = ((y%span)+span)%span
          elif by == 1 y = y < 0 ? 0 : self.ymax vy = -vy*hardness/255
          else life = 0 end
        end
        b[at+12] = life
        b.set(at,x,4) b.set(at+4,y,4) b.set(at+8,vx,2) b.set(at+10,vy,2)
      end
      at += 16
    end
  end
  # Bounded pair search, with a cheap rectangular rejection before resolving a collision.
  # Exchange the dominant velocity component and separate overlapping particles.
  def collide(radius, hardness)
    var b = self.b, i = 0, limit = math.min(size(b),24*16)
    while i < limit
      if b[i+12]
        var x = b.geti(i,4), y = b.geti(i+4,4), j = i+16
        while j < limit
          if b[j+12]
            var dx = x-b.geti(j,4), dy = y-b.geti(j+4,4)
            if math.abs(dx) < radius && math.abs(dy) < radius
              var axis = !self.ymax || math.abs(dx) >= math.abs(dy) ? 0 : 4
              var delta = axis == 0 ? dx : dy
              var off = axis == 0 ? 8 : 10
              var v = b.geti(i+off,2), u = b.geti(j+off,2)
              var push = (radius-int(math.abs(delta))+1)/2 * (delta < 0 ? -1 : 1)
              if delta == 0 || (v-u)*delta < 0
                b.set(i+off,u*hardness/255,2) b.set(j+off,v*hardness/255,2)
              end
              var maxpos = axis == 0 ? self.xmax : self.ymax
              b.set(i+axis,math.max(0,math.min(maxpos,b.geti(i+axis,4)+push)),4)
              b.set(j+axis,math.max(0,math.min(maxpos,b.geti(j+axis,4)-push)),4)
              x = b.geti(i,4) y = b.geti(i+4,4)
            end
          end
          j += 16
        end
      end
      i += 16
    end
  end
  # Motion trails are in the frame. Render with linear splatting and optional larger halos.
  def render(e,f,fade,blur,agecolor,positioncolor)
    if fade == 255 f.fill(e.col[1]) else f.fade(fade,e.col[1]) end
    var b = self.b, at = 0
    while at < size(b)
      var life = b[at+12]
      if life
        var x = b.geti(at,4), y = b.geti(at+4,4), hue = b[at+14]
        if agecolor hue = life*255/b[at+13]
        elif positioncolor hue = (x+y)*255/math.max(1,self.xmax+self.ymax) end
        var c = e.cfi(hue,255, math.min(255,life*16)), magnitude = b[at+15]
        var fx = x & 63, fy = y & 63, px = x >> 6, py = y >> 6
        var i = 0, count = self.h > 1 ? 4 : 2
        while i < count
          var weight = (i&1 ? fx : 64-fx)*((i&2) ? fy : 64-fy)/16
          if weight
            var sx = px+(i&1), sy = py+(i>>1)
            if self.wrapx sx %= self.w end
            if self.wrapy sy %= self.h end
            e.add_xy(f,sx,sy,e.blend(0,c,math.min(255,weight)))
          end
          i += 1
        end
        if magnitude > 64
          var halo = e.blend(0,c,magnitude/2)
          e.add_xy(f,px-1,py,halo) e.add_xy(f,px+1,py,halo)
          if self.h > 1 e.add_xy(f,px,py-1,halo) e.add_xy(f,px,py+1,halo) end
        end
      end
      at += 16
    end
    if blur f.blur(blur) end
  end
end
return Pool
