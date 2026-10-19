class Song
    attr_reader :title, :artist
  
    def initialize(title, artist)
      @title = title
      @artist = artist
    end
  
    def to_s
      "#{artist} — #{title}"
    end
  end
  
  class PlaylistIterator
    include Enumerable
  
    def initialize(songs)
      @songs = songs
      @position = 0
    end
  
    def has_next?
      @position < @songs.size
    end
  
    def next
      raise StopIteration, 'пісні закінчились' unless has_next?
  
      song = @songs[@position]
      @position += 1
      song
    end
  
    def reset
      @position = 0
    end
  
    def each
      return to_enum(:each) unless block_given?
  
      reset
      yield self.next while has_next?
      self
    end
  end
  
  # по черзі
  class SequentialIterator < PlaylistIterator
  end
  
  # перемішати
  class ShuffleIterator < PlaylistIterator
    def initialize(songs, seed: nil)
      random = seed ? Random.new(seed) : Random.new
      super(songs.shuffle(random: random))
    end
  end
  
  # з кінця
  class ReverseIterator < PlaylistIterator
    def initialize(songs)
      super(songs.reverse)
    end
  end
  
  class Playlist
    attr_reader :name
  
    def initialize(name)
      @name = name
      @songs = []
    end
  
    def add_song(song)
      @songs << song
      self
    end
  
    def iterator
      SequentialIterator.new(@songs)
    end
  
    def shuffle_iterator(seed: nil)
      ShuffleIterator.new(@songs, seed: seed)
    end
  
    def reverse_iterator
      ReverseIterator.new(@songs)
    end
  end
  
  class Player
    def play(iterator)
      puts "#{iterator.next}" while iterator.has_next?
    end
  end
  
  # тест
  playlist = Playlist.new('Playlist')
  playlist
    .add_song(Song.new('song1', 'artist1'))
    .add_song(Song.new('song2', 'artist2'))
    .add_song(Song.new('song3', 'artist3'))
    .add_song(Song.new('song4', 'artist4'))
    .add_song(Song.new('song5', 'artist5'))
  player = Player.new
  
  puts "\nпо черзі"
  player.play(playlist.iterator)
  
  puts "\nперемішати"
  player.play(playlist.shuffle_iterator(seed: 3))
  
  puts "\nз кінця"
  player.play(playlist.reverse_iterator)
  
  puts "\n2 незалежні ітератори на одному плейлисті"
  first = playlist.iterator
  second = playlist.iterator
  first.next
  first.next
  puts "1 користувач - #{first.next.title}"
  puts "2 користувач - #{second.next.title}"