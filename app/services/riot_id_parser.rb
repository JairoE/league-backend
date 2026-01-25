class RiotIdParser
  ParsedRiotId = Struct.new(:game_name, :tag_line)

  def self.parse(raw)
    value = raw.to_s.strip
    game_name, tag_line = value.split("#", 2)
    game_name = game_name.to_s.strip
    tag_line = tag_line.to_s.strip
    tag_line = "NA1" if tag_line.empty?

    Rails.logger.info("RiotIdParser.parse raw=#{raw} game_name=#{game_name} tag_line=#{tag_line}")

    if game_name.empty? || tag_line.empty?
      raise ArgumentError, "invalid_riot_id"
    end

    ParsedRiotId.new(game_name, tag_line)
  end
end
