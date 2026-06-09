import UIKit

enum K {

    enum App {
        static let name      = "Bislytrickz Cardking"
        static let tagline   = "Three classic card games. One deck of fun."
    }

    enum Asset {
        static let bg        = "bg"
        static let logo      = "logo"
        static let icon      = "icon"

        static let back      = "back"
        static let reset     = "reset"
        static let info      = "info"
        static let undo      = "undo"
        static let shuffle   = "shuffle"
        static let home      = "home"
        static let about     = "about"
        static let privacy   = "privacy"
        static let dashboard = "dashboard"
        static let history   = "history"
        static let rating    = "rating"
        static let submit    = "submit"
    }

    enum Title {
        static let splash    = "Bislytrickz Cardking"
        static let home      = "Choose a Game"
        static let settings  = "Settings"
        static let dashboard = "Dashboard"
        static let history   = "Play History"
        static let about     = "About Us"
        static let privacy   = "Privacy Policy"
        static let rating    = "Rate Us"

        static let mendikot  = "Mendikot"
        static let acesKings = "Aces & Kings"
        static let bisley    = "Bisley"
    }

    enum Subtitle {
        static let home      = "Pick a table and deal yourself in"
        static let settings  = "Stats, info & preferences"
        static let dashboard = "Your play stats at a glance"
        static let history   = "Every hand you've played"
        static let rating    = "Tap the stars and tell us how we did"

        static let mendikot  = "Capture the Tens · closed-trump trick-taking · You vs CPU"
        static let acesKings = "Build Aces up & Kings down to clear all 52 cards"
        static let bisley    = "13 open columns · Aces up & Kings down by suit"
    }

    enum Button {
        static let letsGetStart = "Let's Get Started"
        static let play         = "Play"
        static let settings     = "Settings"
        static let submitRating = "Submit Rating"
        static let back         = "Back"
        static let reset        = "Reset"
        static let info         = "Info"
        static let newGame      = "New Game"
        static let nextHand     = "Next Hand"
        static let undo         = "Undo"
        static let auto         = "Auto"
        static let close        = "Close"
        static let ok           = "OK"

        static let dashboard    = "Dashboard"
        static let history      = "History"
        static let about        = "About Us"
        static let privacy      = "Privacy Policy"
        static let rate         = "Rate Us"
    }

    enum Rating {
        static let prompt        = "How many stars?"
        static let thanksTitle   = "Thank You!"
        static func thanksBody(_ stars: Int) -> String {
            "You rated us \(stars) star\(stars == 1 ? "" : "s"). We appreciate your feedback!"
        }
        static let pickFirst     = "Tap a star to set your rating first."
        static let captions      = ["Tap to rate", "Poor", "Fair", "Good", "Great", "Excellent"]
    }

    enum Stats {
        static let totalPlays    = "Total Plays"
        static let totalWins     = "Wins"
        static let winRate       = "Win Rate"
        static let timePlayed    = "Time Played"
        static let playsByGame   = "Plays by Game"
        static let winsByGame    = "Wins by Game"
        static let recent        = "Recent Plays"
        static let empty         = "No games played yet.\nPlay a round and your stats will appear here."
        static let emptyHistory  = "No history yet.\nYour completed games will be listed here."
    }

    enum Text {
        static let aboutBody = """
        Bislytrickz Cardking brings together three timeless card games in one elegant table.

        • Mendikot — a fast two-player, closed-trump trick-taking duel where the goal is to capture the Tens.
        • Aces & Kings — a patience game: build the Aces up and the Kings down until every card is home.
        • Bisley — an open-information solitaire across thirteen columns that rewards careful planning.

        Every hand you play is tracked on your personal Dashboard and History so you can watch your skills grow.

        Made with care for players who love a good deal of cards.
        """

        static let privacyBody = """
        Your privacy matters to us.

        Bislytrickz Cardking is a fully offline game. We do not collect, transmit, or sell any personal information.

        • Game statistics (plays, wins and time) are stored only on this device.
        • No account, sign-up, or internet connection is required to play.
        • No third-party advertising or analytics SDKs are bundled in this app.

        Clearing the app's data — or deleting the app — permanently removes all locally stored statistics.

        If you have any questions about this policy, please reach out through the app store listing.
        """

        static let mendikotRules = """
        Goal: capture more Tens than the CPU.

        • The 52-card deck is split 26/26.
        • Tap a card to set it as your hidden trump (you know its suit, the CPU does not).
        • Follow the led suit if you can. If you can't, you may open your trump.
        • The higher card — or the trump — wins the trick and any Tens in it.
        • Capture all four Tens for a Mendikot!
        """

        static let acesRules = """
        Goal: move all 52 cards onto the foundations.

        • Four Ace piles build UP, four King piles build DOWN (any suit).
        • Two reserves and four free cells help you manoeuvre.
        • Tap a card to select it, tap a highlighted pile to move it.
        • Tap a selected card again to auto-send it to a foundation.
        • Turn the stock for fresh cards. Use Undo and Auto to help.
        """

        static let bisleyRules = """
        Goal: send all 52 cards home by suit.

        • Ace foundations (top-left) build UP by suit.
        • King foundations (top-right) build DOWN by suit.
        • Move a column's bottom card onto a foundation, or onto another
          column's bottom card of the same suit and adjacent rank.
        • No group moves and empty columns stay empty.
        • Use Undo and Auto to tidy up.
        """

        static func rulesTitle(for game: String) -> String { "How to play \(game)" }
    }

    enum Game {
        static let mendikot  = "Mendikot"
        static let acesKings = "Aces & Kings"
        static let bisley    = "Bisley"
        static let all       = [mendikot, acesKings, bisley]
    }
}
