# Builds all-time Nick Power Cup player stats from the yearly _data/npcYYYY.csv
# files and makes them available to templates as site.data["players"] and
# site.data["player_records"].
#
# Names are matched case-insensitively. _data/player_aliases.csv maps other
# spellings and nicknames to one name per player. _data/npc_early_winners.csv
# adds wins from years before we kept results.
module PlayerStats
  class Generator < Jekyll::Generator
    safe true
    priority :high

    NOT_PLAYERS = ["BYE"].freeze
    WEEKS = %w[week1 week2 week3].freeze
    PERFECT_NIGHT = 40

    def generate(site)
      aliases = load_aliases(site)
      players = Hash.new do |hash, name|
        hash[name] = {
          "name" => name, "years" => 0, "nights" => 0, "points" => 0,
          "wins" => 0, "podiums" => 0, "perfect_nights" => 0,
          "best_total" => 0, "best_year" => nil
        }
      end

      yearly_results(site).each do |year, rows|
        totals = rows.map { |row| row["total"].to_i }

        rows.each do |row|
          name = canonical(row["name"], aliases)
          next if name.empty? || NOT_PLAYERS.include?(name)

          total = row["total"].to_i
          # Players on the same total share a place.
          place = totals.count { |other| other > total } + 1
          stats = players[name]

          stats["years"] += 1
          stats["points"] += total
          stats["wins"] += 1 if place == 1
          stats["podiums"] += 1 if place <= 3
          if total > stats["best_total"]
            stats["best_total"] = total
            stats["best_year"] = year
          end

          WEEKS.each do |week|
            score = row[week].to_s.strip
            next unless score.match?(/\A\d+\z/)

            stats["nights"] += 1
            stats["perfect_nights"] += 1 if score.to_i == PERFECT_NIGHT
          end
        end
      end

      Array(site.data["npc_early_winners"]).each do |row|
        name = canonical(row["name"], aliases)
        players[name]["wins"] += 1 if players.key?(name)
      end

      list = players.values.sort_by { |stats| [-stats["points"], stats["name"]] }
      list.each do |stats|
        average = stats["nights"].zero? ? 0 : stats["points"].fdiv(stats["nights"])
        stats["average"] = format("%.1f", average)
      end

      site.data["players"] = list
      site.data["player_records"] = records(list)
    end

    private

    def yearly_results(site)
      site.data
        .select { |key, _| key.match?(/\Anpc\d{4}\z/) }
        .map { |key, rows| [key.delete_prefix("npc").to_i, rows] }
        .sort
    end

    def load_aliases(site)
      Array(site.data["player_aliases"]).to_h do |row|
        [normalise(row["alias"]), normalise(row["name"])]
      end
    end

    def canonical(raw_name, aliases)
      name = normalise(raw_name)
      aliases.fetch(name, name)
    end

    def normalise(name)
      name.to_s.strip.squeeze(" ").upcase
    end

    def records(list)
      [
        ["Most nights played", "nights"],
        ["Most points", "points"],
        ["Most wins", "wins"],
        ["Most perfect nights", "perfect_nights"]
      ].map do |label, key|
        best = list.map { |stats| stats[key] }.max
        names = list.select { |stats| stats[key] == best }.map { |stats| stats["name"] }.sort
        { "label" => label, "value" => best, "names" => names }
      end
    end
  end
end
