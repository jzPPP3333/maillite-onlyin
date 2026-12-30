import React from 'react';
import {
  Bell,
  BellOff,
  Check,
  CheckCheck,
  Copy,
  KeyRound,
  Link2,
  ShieldCheck,
} from 'lucide-react';
import type {
  Account,
  Attachment,
  ChatBubbleMessage,
  MessageSummary,
  SenderThread,
  TGPrefAction,
} from '../../api/client';
import { useI18n } from '../../i18n';
import type { FeedbackVersionSelection } from '../../utils/officialFeedback';
import type { ActiveChatTarget } from '../TelegramChatList';

interface TelegramReplyDockProps {
  activeChat: ActiveChatTarget;
  chatIdentity: string;
  headerTitle: string;
  isOTPBot: boolean;
  total: number;
  unreadInLoaded: number;
  currentSenderThread?: SenderThread | null;
  accounts: Account[];
  orderedMessages: ChatBubbleMessage[];
  latestOTPMessage: ChatBubbleMessage | null;
  latestVerifyMessage: ChatBubbleMessage | null;
  copiedId: string | number | null;
  quotedMsg: ChatBubbleMessage | null;
  quotedSelectionNonce?: number;
  replyInputRef: React.RefObject<HTMLTextAreaElement | null>;
  inspectorOpen?: boolean;
  presetSubjectRequest?: { text: string; nonce: number } | null;
  onToggleInspector?: () => void;
  onClearQuotedMsg: () => void;
  onJumpToMessage?: (targetId: number) => void;
  onPreviewQuotedAttachment?: (messageId: number, att: Attachment) => void;
  onCopyTextWithKey: (val: string, key: string | number) => void;
  onPrefAction: (senderKey: string, action: TGPrefAction) => void;
  onMarkChatAllRead: () => void;
  onOpenComposeWithDraft?: (
    presetTo?: string,
    defaultAccountId?: number,
    draftBody?: string,
    draftSubject?: string,
    draftFiles?: File[],
    options?: {
      feedbackVersion?: FeedbackVersionSelection;
      fallbackSubject?: string;
      replyToMsgId?: number;
    }
  ) => void;
  onSentMessage: (
    sent: MessageSummary,
    context?: { stillInOriginChat?: boolean }
  ) => void;
  onQueued?: (...args: never[]) => void;
}

export const TelegramReplyDock: React.FC<TelegramReplyDockProps> = ({
  activeChat,
  isOTPBot,
  total,
  unreadInLoaded,
  currentSenderThread,
  latestOTPMessage,
  latestVerifyMessage,
  copiedId,
  inspectorOpen,
  onToggleInspector,
  onCopyTextWithKey,
  onPrefAction,
  onMarkChatAllRead,
}) => {
  const { tr } = useI18n();

  return (
    <footer className="pointer-events-none tg-floating-dock-veil px-3 sm:px-6 pt-5 pb-[calc(1.25rem+env(safe-area-inset-bottom,0px))] sm:pb-[calc(1.5rem+env(safe-area-inset-bottom,0px))] shrink-0">
      <div className="pointer-events-auto max-w-[760px] mx-auto px-4 py-2.5 rounded-[24px] tg-floating-island border border-black/[0.09] dark:border-white/[0.13] flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-2 min-w-0 text-xs text-[#6e6e73] dark:text-tg-muted tabular-nums">
          {isOTPBot && (
            <span className="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-500/12 text-emerald-700 dark:bg-emerald-500/20 dark:text-emerald-300 text-[11px] font-semibold shrink-0">
              <KeyRound className="w-3 h-3" />
              <span>{tr('验证码聚合', 'OTP Feed')}</span>
            </span>
          )}
          <span className="truncate text-[11px] text-[#86868b] dark:text-tg-subtle">
            {isOTPBot
              ? tr(`共 ${total} 条验证码`, `${total} OTPs total`)
              : tr(`共 ${total} 封邮件`, `${total} emails total`)}
          </span>
        </div>

        <div className="flex flex-wrap items-center gap-1.5 ml-auto">
          {latestOTPMessage && (
            <button
              type="button"
              onClick={() =>
                onCopyTextWithKey(latestOTPMessage.otp_code, 'footer_otp')
              }
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-medium transition-colors cursor-pointer tabular-nums"
            >
              {copiedId === 'footer_otp' ? (
                <>
                  <Check className="w-3.5 h-3.5" />
                  <span>
                    {tr(
                      `已复制 ${latestOTPMessage.otp_code}`,
                      `Copied ${latestOTPMessage.otp_code}`
                    )}
                  </span>
                </>
              ) : (
                <>
                  <Copy className="w-3.5 h-3.5" />
                  <span>
                    {tr(
                      `复制最新码 ${latestOTPMessage.otp_code}`,
                      `Copy latest ${latestOTPMessage.otp_code}`
                    )}
                  </span>
                </>
              )}
            </button>
          )}

          {!latestOTPMessage && latestVerifyMessage?.verify_url && (
            <button
              type="button"
              onClick={() =>
                onCopyTextWithKey(
                  latestVerifyMessage.verify_url!,
                  'footer_verify'
                )
              }
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-tg-accent hover:bg-tg-accent-hover text-white text-xs font-medium transition-colors cursor-pointer"
            >
              {copiedId === 'footer_verify' ? (
                <>
                  <Check className="w-3.5 h-3.5" />
                  <span>{tr('已复制确认链接', 'Verify link copied')}</span>
                </>
              ) : (
                <>
                  <Link2 className="w-3.5 h-3.5" />
                  <span>
                    {tr('复制最新确认链接', 'Copy latest verify link')}
                  </span>
                </>
              )}
            </button>
          )}

          {isOTPBot && onToggleInspector && (
            <button
              type="button"
              onClick={onToggleInspector}
              title={tr(
                '展开最小脱敏接码连接与调用审计 (Alt+I)',
                'Open OTP Bot redacted API connect & audit log (Alt+I)'
              )}
              className={`inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full text-xs font-medium border transition-colors cursor-pointer ${
                inspectorOpen
                  ? 'bg-emerald-500/15 border-emerald-500/40 text-emerald-700 dark:text-emerald-300'
                  : 'bg-black/[0.06] hover:bg-black/[0.1] dark:bg-white/[0.08] dark:hover:bg-white/[0.13] border-transparent text-[#3a3a3c] dark:text-tg-muted'
              }`}
            >
              <ShieldCheck className="w-3.5 h-3.5" />
              <span>{tr('接码连接与审计', 'Connect & Audit')}</span>
            </button>
          )}

          {activeChat.kind === 'sender' && (
            <button
              type="button"
              onClick={() =>
                onPrefAction(
                  activeChat.senderKey,
                  currentSenderThread?.is_muted ? 'unmute' : 'mute'
                )
              }
              className={`inline-flex items-center gap-1 px-3 py-1.5 rounded-full text-xs font-medium transition-colors cursor-pointer ${
                currentSenderThread?.is_muted
                  ? 'bg-amber-500/15 text-amber-700 dark:bg-amber-500/20 dark:text-amber-300'
                  : 'bg-black/[0.06] hover:bg-black/[0.1] dark:bg-white/[0.08] dark:hover:bg-white/[0.13] text-[#3a3a3c] dark:text-tg-muted'
              }`}
            >
              {currentSenderThread?.is_muted ? (
                <>
                  <Bell className="w-3.5 h-3.5" />
                  <span>{tr('开启通知', 'Unmute')}</span>
                </>
              ) : (
                <>
                  <BellOff className="w-3.5 h-3.5" />
                  <span>{tr('静音对话', 'Mute chat')}</span>
                </>
              )}
            </button>
          )}

          {unreadInLoaded > 0 && (
            <button
              type="button"
              onClick={onMarkChatAllRead}
              className="inline-flex items-center gap-1 px-3 py-1.5 rounded-full bg-tg-accent/12 text-tg-accent-ink dark:bg-tg-accent/25 dark:text-tg-accent-soft text-xs font-medium cursor-pointer"
            >
              <CheckCheck className="w-3.5 h-3.5" />
              <span>{tr('全部已读', 'Mark all read')}</span>
            </button>
          )}
        </div>
      </div>
    </footer>
  );
};
