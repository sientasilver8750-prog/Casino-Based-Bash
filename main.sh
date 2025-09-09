import json
import time
from random import choice, randint

# Game state
total_points = 0
games_played = 0
current_difficulty = "Medium"
player_history = []  # Track player moves for AI

# Difficulty settings
difficulties = {
    'Easy': {'multiplier': 1, 'ai_smart': False, 'winning_score': 3, 'description': 'Random computer choices'},
    'Medium': {'multiplier': 1.5, 'ai_smart': True, 'winning_score': 6, 'description': 'Computer learns your patterns'},
    'Hard': {'multiplier': 2, 'ai_smart': True, 'winning_score': 10, 'description': 'Smart AI + more aggressive play'}
}

# Save system functions
def save_game():
    """Automatically save game progress to file"""
    game_data = {
        'total_points': total_points,
        'games_played': games_played,
        'current_difficulty': current_difficulty,
        'upgrades': upgrades
    }
    try:
        with open('game_save.json', 'w') as f:
            json.dump(game_data, f)
    except Exception:
        pass  # Silent fail - don't interrupt gameplay

def load_game():
    """Load saved game progress"""
    global total_points, games_played, current_difficulty, upgrades
    try:
        with open('game_save.json', 'r') as f:
            game_data = json.load(f)
            total_points = game_data.get('total_points', 0)
            games_played = game_data.get('games_played', 0)
            current_difficulty = game_data.get('current_difficulty', 'Medium')
            # Update upgrades while preserving structure
            loaded_upgrades = game_data.get('upgrades', {})
            for key, upgrade in upgrades.items():
                if key in loaded_upgrades:
                    upgrade['owned'] = loaded_upgrades[key].get('owned', False)
    except (FileNotFoundError, json.JSONDecodeError, KeyError):
        pass  # Use default values if save file doesn't exist or is corrupted

# Upgrade system
upgrades = {
    'lucky_charm': {
        'cost': 5, 'owned': False, 'name': 'Lucky Charm', 
        'description': '75% chance to win tied rounds',
        'rarity': 'common', 'rarity_emoji': '🟢'
    },
    'double_points': {
        'cost': 8, 'owned': False, 'name': 'Double Points',
        'description': 'Earn 2 points per win instead of 1',
        'rarity': 'uncommon', 'rarity_emoji': '🔵'
    },
    'mind_reader': {
        'cost': 12, 'owned': False, 'name': 'Mind Reader',
        'description': '35% chance to see computer choice first',
        'rarity': 'epic', 'rarity_emoji': '🟠'
    },
    'comeback_king': {
        'cost': 15, 'owned': False, 'name': 'Comeback King',
        'description': 'Bonus point when losing by 2+ points',
        'rarity': 'rare', 'rarity_emoji': '🟣'
    },
    'victory_bonus': {
        'cost': 20, 'owned': False, 'name': 'Victory Bonus',
        'description': 'Get 3 extra points when winning a match',
        'rarity': 'legendary', 'rarity_emoji': '🟡'
    }
}

# Visual sound effects for console
def play_sound_effect(effect_type):
    """Create visual sound effects since audio isn't available"""
    effects = {
        'win': '🎉 *DING DING DING!* 🎉',
        'lose': '💀 *BWAAAH* 💀',
        'tie': '😐 *beep* 😐',
        'start': '🎵 *GAME STARTING* 🎵',
        'victory': '🏆 *VICTORY FANFARE* 🏆',
        'upgrade': '⭐ *UPGRADE ACQUIRED* ⭐',
        'shop': '🛒 *WELCOME TO SHOP* 🛒',
        'lucky': '🍀 *LUCKY BREAK* 🍀',
        'mind_read': '🧠 *MIND READING* 🧠',
        'comeback': '💪 *COMEBACK BONUS* 💪'
    }
    if effect_type in effects:
        print(effects[effect_type])
        time.sleep(0.5)

def get_computer_choice():
    """Get computer choice based on difficulty and player history"""
    objects = ["rock", "paper", "scissors"]
    
    if not difficulties[current_difficulty]['ai_smart'] or len(player_history) < 3:
        # Easy mode or not enough data - random choice
        return choice(objects)
    
    # Smart AI: analyze player patterns
    if len(player_history) >= 3:
        recent_moves = player_history[-3:]
        
        # Count player's most frequent recent choice
        move_counts = {'rock': 0, 'paper': 0, 'scissors': 0}
        for move in recent_moves:
            if move in move_counts:
                move_counts[move] += 1
        
        most_common = max(move_counts, key=lambda x: move_counts[x])
        
        # Counter the most common move
        counters = {'rock': 'paper', 'paper': 'scissors', 'scissors': 'rock'}
        predicted_counter = counters[most_common]
        
        # Hard mode: more aggressive prediction
        if current_difficulty == "Hard":
            if randint(1, 100) <= 70:  # 70% chance to use counter
                return predicted_counter
        else:  # Medium mode
            if randint(1, 100) <= 50:  # 50% chance to use counter
                return predicted_counter
    
    # Fallback to random
    return choice(objects)

def set_difficulty():
    """Allow player to change difficulty"""
    global current_difficulty
    
    print("=" * 50)
    print("🎯 DIFFICULTY SELECTION")
    print("=" * 50)
    
    for i, (diff_name, diff_info) in enumerate(difficulties.items(), 1):
        current = "⭐ CURRENT" if diff_name == current_difficulty else ""
        mult_text = f"{diff_info['multiplier']}x points"
        score_text = f"First to {diff_info['winning_score']}"
        print(f"{i}. {diff_name} - {score_text} - {mult_text} - {diff_info['description']} {current}")
    
    try:
        choice_num = input("\nSelect difficulty (1-3) or press Enter to keep current: ").strip()
        if choice_num and choice_num.isdigit():
            choice_idx = int(choice_num) - 1
            diff_names = list(difficulties.keys())
            if 0 <= choice_idx < len(diff_names):
                current_difficulty = diff_names[choice_idx]
                save_game()  # Autosave after difficulty change
                print(f"🎯 Difficulty set to {current_difficulty}!")
                time.sleep(1)
    except (ValueError, IndexError):
        pass

def show_gambling_shop():
    """Display gambling shop with guaranteed upgrades based on rarity"""
    global total_points
    
    play_sound_effect('shop')
    print("=" * 60)
    print("🎰 UPGRADE CASINO - GUARANTEED UPGRADES! 🎰")
    print(f"💰 Your Points: {total_points}")
    print("=" * 60)
    
    # Show owned upgrades
    owned_upgrades = []
    for u in upgrades.values():
        if u['owned']:
            owned_upgrades.append(f"{u['rarity_emoji']} {u['name']}")
    if owned_upgrades:
        print(f"✅ Owned Upgrades: {', '.join(owned_upgrades)}")
        print()
    
    # Show available upgrades by rarity
    available_by_rarity = {
        'common': [],
        'uncommon': [],
        'rare': [],
        'epic': [],
        'legendary': []
    }
    
    for key, upgrade in upgrades.items():
        if not upgrade['owned']:
            available_by_rarity[upgrade['rarity']].append(key)
    
    print("🎁 AVAILABLE UPGRADES BY RARITY:")
    rarity_info = {
        'common': '🟢 Common',
        'uncommon': '🔵 Uncommon', 
        'rare': '🟣 Rare',
        'epic': '🟠 Epic',
        'legendary': '🟡 Legendary'
    }
    
    for rarity, emoji_name in rarity_info.items():
        count = len(available_by_rarity[rarity])
        if count > 0:
            print(f"   {emoji_name}: {count} available")
    print()
    
    # Define gambling tiers with rarity chances
    gambling_tiers = {
        '1': {
            'name': 'BASIC PACK',
            'cost': 3,
            'rarity_chances': {
                'common': 60,
                'uncommon': 30,
                'rare': 8,
                'epic': 2,
                'legendary': 0
            },
            'description': '60% Common | 30% Uncommon | 8% Rare | 2% Epic'
        },
        '2': {
            'name': 'PREMIUM PACK',
            'cost': 6,
            'rarity_chances': {
                'common': 30,
                'uncommon': 40,
                'rare': 20,
                'epic': 8,
                'legendary': 2
            },
            'description': '30% Common | 40% Uncommon | 20% Rare | 8% Epic | 2% Legendary'
        },
        '3': {
            'name': 'LEGENDARY PACK',
            'cost': 12,
            'rarity_chances': {
                'common': 10,
                'uncommon': 20,
                'rare': 30,
                'epic': 25,
                'legendary': 15
            },
            'description': '10% Common | 20% Uncommon | 30% Rare | 25% Epic | 15% Legendary'
        }
    }
    
    print("🎲 PACK OPTIONS (GUARANTEED UPGRADE!):")
    for key, tier in gambling_tiers.items():
        affordable = "💰" if total_points >= tier['cost'] else "❌"
        print(f"{key}. {tier['name']} ({tier['cost']} points) {affordable}")
        print(f"   {tier['description']}")
        print()
    
    # Check if any upgrades are available
    total_available = sum(len(upgrades_list) for upgrades_list in available_by_rarity.values())
    
    if total_available == 0:
        print("🌟 YOU OWN ALL UPGRADES! NOTHING LEFT TO GAMBLE FOR!")
        time.sleep(2)
        return
    
    if total_points >= 3:  # Minimum bet
        try:
            choice = input("Choose your pack (1-3) or press Enter to leave: ").strip()
            if choice in gambling_tiers:
                tier = gambling_tiers[choice]
                if total_points >= tier['cost']:
                    total_points -= tier['cost']
                    save_game()  # Autosave after spending points
                    
                    # Gambling animation
                    print(f"\n🎰 OPENING {tier['name']}... 🎰")
                    for i in range(3):
                        print("✨ Revealing...")
                        time.sleep(0.8)
                    
                    # Determine rarity based on chances
                    roll = randint(1, 100)
                    cumulative = 0
                    selected_rarity = 'common'
                    
                    for rarity, chance in tier['rarity_chances'].items():
                        cumulative += chance
                        if roll <= cumulative and len(available_by_rarity[rarity]) > 0:
                            selected_rarity = rarity
                            break
                    
                    # If selected rarity has no available upgrades, find next best
                    rarity_order = ['legendary', 'epic', 'rare', 'uncommon', 'common']
                    if len(available_by_rarity[selected_rarity]) == 0:
                        for backup_rarity in rarity_order:
                            if len(available_by_rarity[backup_rarity]) > 0:
                                selected_rarity = backup_rarity
                                break
                    
                    # Select random upgrade from chosen rarity
                    from random import choice as random_choice
                    won_upgrade_key = random_choice(available_by_rarity[selected_rarity])
                    won_upgrade = upgrades[won_upgrade_key]
                    upgrades[won_upgrade_key]['owned'] = True
                    
                    # Display exciting result
                    print("\n🎊 PACK OPENED! 🎊")
                    print(f"{won_upgrade['rarity_emoji']} {won_upgrade['rarity'].upper()} UPGRADE!")
                    print(f"🎉 YOU WON: {won_upgrade['name']}!")
                    print(f"🌟 {won_upgrade['description']}")
                    
                    # Play appropriate sound based on rarity
                    if selected_rarity in ['legendary', 'epic']:
                        play_sound_effect('victory')
                    else:
                        play_sound_effect('upgrade')
                    
                    save_game()  # Save after gambling result
                    print(f"\n💰 Current Points: {total_points}")
                    time.sleep(3)
                else:
                    print("❌ Not enough points for this pack!")
                    time.sleep(1)
        except (ValueError, KeyError):
            pass
    else:
        print("💸 You need at least 3 points to open a pack!")
        print("Win some games first!")
        time.sleep(1)

def play_round(computer_choice, player_choice):
    """Play a single round with upgrade effects"""
    global total_points
    
    # Track player move for AI learning
    if player_choice in ["rock", "paper", "scissors"]:
        player_history.append(player_choice)
    
    points_earned = 0
    
    # Mind Reader upgrade
    if upgrades['mind_reader']['owned'] and randint(1, 100) <= 35:
        play_sound_effect('mind_read')
        print(f"🧠 Mind Reader activated! Computer will choose: {computer_choice}")
        time.sleep(1)
        player_choice = input(
            "What will you choose NOW? Rock, Paper, or Scissors: "
        ).lower().strip()
        print(f"You chose: {player_choice}")
        print(f"Computer chose: {computer_choice}")
    else:
        print(f"You chose: {player_choice}")
        print(f"Computer chose: {computer_choice}")
    
    # Determine winner
    if player_choice == computer_choice:
        # Lucky Charm upgrade for ties
        if upgrades['lucky_charm']['owned'] and randint(1, 100) <= 75:
            play_sound_effect('lucky')
            print("🍀 Lucky Charm activated! You win the tie!")
            print("BROOOOO LUCKY!")
            base_points = 2 if upgrades['double_points']['owned'] else 1
            points_earned = int(base_points * difficulties[current_difficulty]['multiplier'])
            result = 'player_win'
        else:
            print("BRO")
            print("It's a tie! No points awarded.")
            play_sound_effect('tie')
            result = 'tie'
    elif (player_choice == "rock" and computer_choice == "scissors") or \
         (player_choice == "paper" and computer_choice == "rock") or \
         (player_choice == "scissors" and computer_choice == "paper"):
        print("BROOOOO U WON!")
        play_sound_effect('win')
        base_points = 2 if upgrades['double_points']['owned'] else 1
        points_earned = int(base_points * difficulties[current_difficulty]['multiplier'])
        result = 'player_win'
    else:
        print("LOLOLOLOL I WON!")
        play_sound_effect('lose')
        result = 'computer_win'
    
    total_points += points_earned
    if points_earned > 0:
        difficulty_text = f" ({current_difficulty} {difficulties[current_difficulty]['multiplier']}x)"
        bonus_text = " Double Points!" if upgrades['double_points']['owned'] else ""
        print(f"💰 +{points_earned} points earned{difficulty_text}{bonus_text}")
    
    return result

def play_game():
    """Play a complete match"""
    global total_points, games_played
    
    games_played += 1
    objects = ["rock", "paper", "scissors"]
    player_score = 0
    computer_score = 0
    winning_score = difficulties[current_difficulty]['winning_score']
    
    print(f"\n🎮 GAME {games_played}")
    print("=== ROCK PAPER SCISSORS BATTLE ===")
    print(f"First to {winning_score} points wins!")
    print(f"💰 Total Points: {total_points}")
    print(f"🎯 Difficulty: {current_difficulty} ({difficulties[current_difficulty]['multiplier']}x points)")
    
    # Show owned upgrades
    owned = [u['name'] for u in upgrades.values() if u['owned']]
    if owned:
        print(f"⭐ Active Upgrades: {', '.join(owned)}")
    
    print("🔊 Visual sound effects enabled!")
    print()
    play_sound_effect('start')
    
    while player_score < winning_score and computer_score < winning_score:
        computer_choice = get_computer_choice()
        player_choice = input(
            "What will you choose? Rock, Paper, or Scissors: "
        ).lower().strip()
        
        if player_choice not in objects:
            print("IFHY")
            print("Invalid choice! Try again.")
            continue
        
        result = play_round(computer_choice, player_choice)
        
        if result == 'player_win':
            player_score += 1
        elif result == 'computer_win':
            computer_score += 1
            
            # Comeback King upgrade
            comeback_active = upgrades['comeback_king']['owned']
            if comeback_active and (computer_score - player_score >= 2):
                play_sound_effect('comeback')
                total_points += 1
                print("💪 Comeback King activated! +1 bonus point for being behind!")
        
        print(f"Score - You: {player_score} | Computer: {computer_score}")
        print("-" * 40)
    
    # Final result
    print()
    print("=== FINAL RESULT ===")
    if player_score >= winning_score:
        print("🎉 CONGRATULATIONS! YOU WON THE MATCH! 🎉")
        play_sound_effect('victory')
        
        # Victory Bonus upgrade
        if upgrades['victory_bonus']['owned']:
            total_points += 3
            print("🏆 Victory Bonus activated! +3 bonus points!")
            
    else:
        print("💀 COMPUTER WINS THE MATCH! BETTER LUCK NEXT TIME! 💀")
        play_sound_effect('lose')
    
    print(f"Final Score - You: {player_score} | Computer: {computer_score}")
    print(f"💰 Total Points: {total_points}")
    save_game()  # Autosave after each game

def admin_panel():
    """Secret admin panel for testing and cheats"""
    global total_points, games_played, current_difficulty
    
    print("\n" + "=" * 60)
    print("🔧 ADMIN PANEL - DEVELOPER MODE ACTIVATED 🔧")
    print("=" * 60)
    print("Welcome to the secret admin panel!")
    print("Here you can modify game settings for testing.")
    print("=" * 60)
    
    while True:
        print(f"\n💰 Current Points: {total_points}")
        print(f"🎮 Games Played: {games_played}")
        print(f"🎯 Difficulty: {current_difficulty}")
        
        owned_upgrades = [u['name'] for u in upgrades.values() if u['owned']]
        print(f"⭐ Owned Upgrades: {len(owned_upgrades)}/5")
        if owned_upgrades:
            for upgrade in owned_upgrades:
                print(f"   ✅ {upgrade}")
        
        print("\n🛠️ ADMIN OPTIONS:")
        print("1. Set Points")
        print("2. Set Games Played")
        print("3. Give All Upgrades")
        print("4. Remove All Upgrades")
        print("5. Give Specific Upgrade")
        print("6. Remove Specific Upgrade")
        print("7. Set Difficulty")
        print("8. Reset Everything")
        print("9. Exit Admin Panel")
        
        admin_choice = input("\nAdmin Command: ").strip()
        
        if admin_choice == "1":
            try:
                new_points = int(input("Enter new point value: "))
                total_points = max(0, new_points)
                save_game()
                print(f"✅ Points set to {total_points}")
            except ValueError:
                print("❌ Invalid number!")
                
        elif admin_choice == "2":
            try:
                new_games = int(input("Enter new games played: "))
                games_played = max(0, new_games)
                save_game()
                print(f"✅ Games played set to {games_played}")
            except ValueError:
                print("❌ Invalid number!")
                
        elif admin_choice == "3":
            for upgrade_key in upgrades:
                upgrades[upgrade_key]['owned'] = True
            save_game()
            print("✅ All upgrades unlocked!")
            
        elif admin_choice == "4":
            for upgrade_key in upgrades:
                upgrades[upgrade_key]['owned'] = False
            save_game()
            print("✅ All upgrades removed!")
            
        elif admin_choice == "5":
            print("\nAvailable upgrades:")
            for i, (key, upgrade) in enumerate(upgrades.items(), 1):
                status = "✅ OWNED" if upgrade['owned'] else "❌ NOT OWNED"
                print(f"{i}. {upgrade['name']} ({upgrade['rarity']}) - {status}")
            
            try:
                upgrade_num = int(input("Enter upgrade number to give: "))
                upgrade_keys = list(upgrades.keys())
                if 1 <= upgrade_num <= len(upgrade_keys):
                    upgrade_key = upgrade_keys[upgrade_num - 1]
                    upgrades[upgrade_key]['owned'] = True
                    save_game()
                    print(f"✅ Gave {upgrades[upgrade_key]['name']}!")
                else:
                    print("❌ Invalid upgrade number!")
            except ValueError:
                print("❌ Invalid number!")
                
        elif admin_choice == "6":
            print("\nOwned upgrades:")
            owned_keys = [(k, v) for k, v in upgrades.items() if v['owned']]
            if not owned_keys:
                print("No upgrades to remove!")
                continue
                
            for i, (key, upgrade) in enumerate(owned_keys, 1):
                print(f"{i}. {upgrade['name']} ({upgrade['rarity']})")
            
            try:
                upgrade_num = int(input("Enter upgrade number to remove: "))
                if 1 <= upgrade_num <= len(owned_keys):
                    upgrade_key = owned_keys[upgrade_num - 1][0]
                    upgrades[upgrade_key]['owned'] = False
                    save_game()
                    print(f"✅ Removed {upgrades[upgrade_key]['name']}!")
                else:
                    print("❌ Invalid upgrade number!")
            except ValueError:
                print("❌ Invalid number!")
                
        elif admin_choice == "7":
            print("\nDifficulty options:")
            for i, (diff_name, diff_info) in enumerate(difficulties.items(), 1):
                current_marker = "⭐ CURRENT" if diff_name == current_difficulty else ""
                print(f"{i}. {diff_name} - {diff_info['description']} {current_marker}")
            
            try:
                diff_num = int(input("Enter difficulty number: "))
                diff_names = list(difficulties.keys())
                if 1 <= diff_num <= len(diff_names):
                    current_difficulty = diff_names[diff_num - 1]
                    save_game()
                    print(f"✅ Difficulty set to {current_difficulty}!")
                else:
                    print("❌ Invalid difficulty number!")
            except ValueError:
                print("❌ Invalid number!")
                
        elif admin_choice == "8":
            confirm = input("Reset EVERYTHING? Type 'RESET' to confirm: ")
            if confirm == "RESET":
                total_points = 0
                games_played = 0
                current_difficulty = "Medium"
                for upgrade_key in upgrades:
                    upgrades[upgrade_key]['owned'] = False
                save_game()
                print("✅ Everything reset to defaults!")
            else:
                print("❌ Reset cancelled.")
                
        elif admin_choice == "9":
            print("👋 Exiting admin panel...")
            break
        else:
            print("❌ Invalid admin command!")
        
        time.sleep(1.5)

def main():
    """Main game loop with upgrade system"""
    load_game()  # Load saved progress on startup
    print("🎮 ROCK PAPER SCISSORS: REBORN 🎮")
    print("Win rounds to earn points and buy powerful upgrades!")
    
    while True:
        print("\n" + "=" * 50)
        print("MAIN MENU")
        print(f"💰 Points: {total_points} | Games Played: {games_played}")
        print(f"🎯 Current Difficulty: {current_difficulty}")
        print("=" * 50)
        print("1. Play Game")
        print("2. Upgrade Casino 🎰")
        print("3. Change Difficulty")
        print("4. Quit")
        
        choice = input("\nChoose an option (1-4): ").strip()
        
        if choice == "1":
            play_game()
        elif choice == "2":
            show_gambling_shop()
        elif choice == "3":
            set_difficulty()
        elif choice == "4":
            print("Thanks for playing! 👋")
            break
        elif choice.lower() == "admin panel":
            admin_panel()
        else:
            print("Invalid choice! Please enter 1, 2, 3, or 4.")
            time.sleep(1)

if __name__ == "__main__":
    main()
